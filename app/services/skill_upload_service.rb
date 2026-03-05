require 'zip'
require 'yaml'
require 'digest'

class SkillUploadService
  MAX_SIZE = 50.megabytes
  ALLOWED_EXTENSIONS = %w[.md .txt .json .yaml .yml .js .ts .py .rb .sh .xml .html .css .csv]

  attr_reader :errors

  def initialize(user, file_or_path, slug_override: nil, name_override: nil, version_override: nil, status_override: nil, tags: nil, changelog: nil, existing_skill: nil)
    @user = user
    @file_or_path = file_or_path
    @slug_override = slug_override
    @name_override = name_override
    @version_override = version_override
    @status_override = status_override
    @tags = tags
    @changelog = changelog
    @existing_skill = existing_skill
    @errors = []
  end

  def call
    validate_input!
    extract_files!
    parse_skill_metadata!
    validate_skill_data!
    create_skill_and_version!
    calculate_fingerprint!
    maintain_latest_tag!
    enqueue_safety_scans! if @skill.visibility == 'public'

    @skill
  rescue => e
    @errors << e.message
    nil
  end

  private

  def validate_input!
    if @file_or_path.respond_to?(:path)
      # Uploaded file
      raise "File too large (max #{MAX_SIZE / 1.megabyte}MB)" if @file_or_path.size > MAX_SIZE
    end
  end

  def extract_files!
    @files = {}
    total_size = 0

    if @file_or_path.respond_to?(:path) && @file_or_path.path.end_with?('.zip')
      Rails.logger.info "[SkillUploadService] ZIP file path: #{@file_or_path.path}"

      zip_size = File.size(@file_or_path.path)
      Rails.logger.info "[SkillUploadService] ZIP file size: #{zip_size} bytes"

      # DEBUG: Save a copy for inspection
      debug_path = "/tmp/debug_skill_#{Time.now.to_i}.zip"
      FileUtils.cp(@file_or_path.path, debug_path)
      Rails.logger.info "[SkillUploadService] DEBUG: Saved copy to #{debug_path}"

      Zip::File.open(@file_or_path.path) do |zip_file|
        # Detect if all entries share a common top-level directory (outer wrapper)
        entries = zip_file.reject(&:directory?)

        Rails.logger.info "[SkillUploadService] ZIP entries count: #{entries.count}"
        Rails.logger.info "[SkillUploadService] ZIP entries: #{entries.map(&:name).inspect}"

        top_dirs = entries.map { |e| e.name.split('/').first }.uniq
        strip_prefix = top_dirs.length == 1 ? "#{top_dirs.first}/" : nil

        Rails.logger.info "[SkillUploadService] Top dirs: #{top_dirs.inspect}, strip_prefix: #{strip_prefix.inspect}"

        entries.each do |entry|
          path = strip_prefix ? entry.name.sub(strip_prefix, '') : entry.name
          next if path.empty?

          Rails.logger.info "[SkillUploadService] Processing: #{entry.name} -> #{path}"

          ext = File.extname(path)
          raise "Invalid file type: #{ext}" unless ALLOWED_EXTENSIONS.include?(ext)

          content = entry.get_input_stream.read
          total_size += content.bytesize
          raise "Total size exceeds #{MAX_SIZE / 1.megabyte}MB" if total_size > MAX_SIZE

          @files[path] = content
        end
      end
    elsif @file_or_path.is_a?(String) && File.directory?(@file_or_path)
      Dir.glob("#{@file_or_path}/**/*").each do |file_path|
        next if File.directory?(file_path)

        ext = File.extname(file_path)
        raise "Invalid file type: #{ext}" unless ALLOWED_EXTENSIONS.include?(ext)

        content = File.read(file_path)
        total_size += content.bytesize
        raise "Total size exceeds #{MAX_SIZE / 1.megabyte}MB" if total_size > MAX_SIZE

        relative_path = file_path.sub("#{@file_or_path}/", '')
        @files[relative_path] = content
      end
    else
      raise "Invalid input: must be ZIP file or directory path"
    end

    Rails.logger.info "[SkillUploadService] Final files keys: #{@files.keys.inspect}"
    raise "SKILL.md not found" unless @files.key?('SKILL.md')
  end

  def parse_skill_metadata!
    skill_md = @files['SKILL.md']

    # Extract YAML frontmatter
    if skill_md =~ /\A---\s*\n(.*?)\n---\s*\n/m
      frontmatter = YAML.safe_load($1)
      @metadata = {
        name: frontmatter['name'],
        description: frontmatter['description'],
        version: frontmatter['version'],
        homepage: frontmatter['homepage'],
        emoji: frontmatter['emoji']
      }
    else
      raise "SKILL.md must contain YAML frontmatter"
    end
  end

  def validate_skill_data!
    # Form fields override SKILL.md values
    @metadata[:name]    = @name_override    if @name_override.present?
    @metadata[:version] = @version_override if @version_override.present?

    raise "Missing name in SKILL.md" unless @metadata[:name].present?
    raise "Missing version in SKILL.md" unless @metadata[:version].present?

    # Use slug override if provided, otherwise generate from name
    @slug = @slug_override.presence || @metadata[:name].downcase.gsub(/[^a-z0-9]+/, '-').gsub(/^-|-$/, '')
    raise "Invalid slug format" unless @slug =~ Skill::SLUG_FORMAT
    raise "Slug length must be 1-50 characters" unless @slug.length.between?(1, 50)

    # Check slug availability (skip if updating existing skill)
    if @existing_skill.nil?
      if Skill.exists?(slug: @slug)
        raise "Slug '#{@slug}' is already taken"
      end

      if SkillReservedSlug.active.exists?(slug: @slug)
        raise "Slug '#{@slug}' is reserved"
      end
    end

    # Validate semver
    begin
      new_version = Gem::Version.new(@metadata[:version])

      # If updating existing skill, ensure version is greater
      if @existing_skill
        latest = @existing_skill.skill_versions.order(created_at: :desc).first
        if latest && new_version <= Gem::Version.new(latest.version)
          raise "Version must be greater than current version #{latest.version}"
        end
      end
    rescue ArgumentError
      raise "Invalid semantic version: #{@metadata[:version]}"
    end
  end

  def create_skill_and_version!
    ActiveRecord::Base.transaction do
      if @existing_skill
        # Update existing skill
        @skill = @existing_skill
        @skill.update!(
          name: @metadata[:name],
          description: @metadata[:description],
          homepage: @metadata[:homepage],
          emoji: @metadata[:emoji],
          version: @metadata[:version],
          status: @status_override.presence_in(%w[draft protected published]) || @skill.status
        )
      else
        # Create new skill
        @skill = @user.skills.create!(
          name: @metadata[:name],
          description: @metadata[:description],
          slug: @slug,
          homepage: @metadata[:homepage],
          emoji: @metadata[:emoji],
          version: @metadata[:version],
          visibility: 'private',
          status: @status_override.presence_in(%w[draft protected published]) || 'draft'
        )
      end

      @skill_version = @skill.skill_versions.create!(
        version: @metadata[:version],
        checksum: Digest::SHA256.hexdigest(@files.values.join),
        file_count: @files.size,
        release_notes: @changelog,
        published_at: Time.current
      )

      # Attach ZIP to S3 via Active Storage
      attach_zip_to_version!

      # Create SkillFile records (metadata only, no content)
      @files.each do |path, content|
        @skill_version.skill_files.create!(
          path: path,
          content_type: mime_type_for(path),
          size: content.bytesize
        )
      end
    end
  end

  def attach_zip_to_version!
    require 'tempfile'

    temp_zip = Tempfile.new(['skill', '.zip'])
    Zip::File.open(temp_zip.path, Zip::File::CREATE) do |zipfile|
      @files.each do |path, content|
        zipfile.get_output_stream(path) { |f| f.write(content) }
      end
    end

    env_prefix = case Rails.env
                 when 'production'  then 'prod'
                 when 'test'        then 'test'
                 else                    'dev'
                 end

    filename  = "#{@slug}-#{@metadata[:version]}.zip"
    s3_key    = "openclacky/skills/#{env_prefix}/#{@slug}/#{filename}"

    blob = ActiveStorage::Blob.create_before_direct_upload!(
      filename:     filename,
      byte_size:    File.size(temp_zip.path),
      checksum:     Digest::MD5.file(temp_zip.path).base64digest,
      content_type: 'application/zip',
      key:          s3_key
    )
    blob.upload(File.open(temp_zip.path))
    @skill_version.zip_archive.attach(blob)

    temp_zip.close
    temp_zip.unlink
  end

  def calculate_fingerprint!
    content_hash = Digest::SHA256.hexdigest(@files.values.sort.join)
    @skill.update!(fingerprint: content_hash)
  end

  def maintain_latest_tag!
    # Remove existing 'latest' tag
    @skill.skill_version_tags.where(name: 'latest').destroy_all

    # Create new 'latest' tag
    @skill.skill_version_tags.create!(
      skill_version: @skill_version,
      name: 'latest'
    )
  end

  def enqueue_safety_scans!
    SkillSafetyVirusTotalJob.perform_later(@skill.id, @skill_version.id)
    SkillSafetyLlmJob.perform_later(@skill.id, @skill_version.id)
  end

  def mime_type_for(path)
    case File.extname(path)
    when '.md' then 'text/markdown'
    when '.txt' then 'text/plain'
    when '.json' then 'application/json'
    when '.yaml', '.yml' then 'application/x-yaml'
    when '.js' then 'application/javascript'
    when '.ts' then 'application/typescript'
    when '.py' then 'text/x-python'
    when '.rb' then 'text/x-ruby'
    when '.sh' then 'application/x-sh'
    when '.xml' then 'application/xml'
    when '.html' then 'text/html'
    when '.css' then 'text/css'
    else 'application/octet-stream'
    end
  end
end
