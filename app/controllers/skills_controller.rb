class SkillsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_skill, only: [:show, :edit, :update, :destroy, :encrypt, :update_status]

  def index
    @skills = current_user.skills.order(created_at: :desc).page(params[:page]).per(20)
    @stats = {
      total: current_user.skills.count,
      draft: current_user.skills.by_status('draft').count,
      protected: current_user.skills.by_status('protected').count,
      published: current_user.skills.by_status('published').count
    }
  end

  def show
  end

  def new
    @skill = current_user.skills.build(status: 'draft', version: '1.0.0')
  end

  def create
    uploaded_zip  = params[:skill]&.dig(:skill_zip)
    uploaded_files = params[:skill]&.dig(:skill_files)

    if uploaded_zip || uploaded_files
      # File upload path
      if uploaded_files.present?
        uploaded_zip = create_zip_from_files(uploaded_files)
      end

      service = SkillUploadService.new(
        current_user,
        uploaded_zip,
        slug_override:      params[:skill][:slug].presence,
        name_override:      params[:skill][:name].presence,
        version_override:   params[:skill][:version].presence,
        status_override:    params[:skill][:status].presence,
        tags:               params[:skill][:tags].presence,
        changelog:          params[:skill][:changelog].presence
      )
      @skill = service.call

      if @skill
        session.delete(:skill_upload_cache)
        redirect_to skill_path(@skill), notice: t('skills.flash.created')
      else
        # Cache file list for re-render
        session[:skill_upload_cache] = extract_file_list_from_zip(uploaded_zip)
        flash.now[:alert] = service.errors.first
        @skill = current_user.skills.build(
          slug:        params[:skill][:slug],
          name:        params[:skill][:name],
          version:     params[:skill][:version],
          status:      params[:skill][:status],
          description: params[:skill][:description]
        )
        render :new, status: :unprocessable_entity
      end
    else
      # No file uploaded — build from params and show error
      @skill = current_user.skills.build(
        slug:        params.dig(:skill, :slug),
        name:        params.dig(:skill, :name),
        version:     params.dig(:skill, :version),
        status:      params.dig(:skill, :status),
        description: params.dig(:skill, :description)
      )
      flash.now[:alert] = 'Please upload a skill file or folder.'
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    uploaded_zip  = params[:skill]&.dig(:skill_zip)
    uploaded_files = params[:skill]&.dig(:skill_files)

    # If new files uploaded, create a new version
    if uploaded_zip || uploaded_files
      if uploaded_files.present?
        uploaded_zip = create_zip_from_files(uploaded_files)
      end

      service = SkillUploadService.new(
        current_user,
        uploaded_zip,
        slug_override:      @skill.slug,
        name_override:      params[:skill][:name].presence,
        version_override:   params[:skill][:version].presence,
        status_override:    params[:skill][:status].presence,
        tags:               params[:skill][:tags].presence,
        changelog:          params[:skill][:changelog].presence,
        existing_skill:     @skill
      )
      updated_skill = service.call

      if updated_skill
        session.delete(:skill_upload_cache)
        redirect_to skill_path(@skill), notice: t('skills.flash.version_created')
      else
        session[:skill_upload_cache] = extract_file_list_from_zip(uploaded_zip)
        flash.now[:alert] = service.errors.first
        render :edit, status: :unprocessable_entity
      end
    else
      # Just update metadata without new version
      if @skill.update(skill_params)
        redirect_to skill_path(@skill), notice: t('skills.flash.updated')
      else
        render :edit, status: :unprocessable_entity
      end
    end
  end

  def destroy
    @skill.destroy
    redirect_to skills_path, notice: t('skills.flash.deleted')
  end

  def update_status
    new_status = params[:status]
    if %w[draft protected published].include?(new_status)
      @skill.update!(status: new_status)
    end
    render :update_status, status: :ok
  end

  def encrypt
    unless @skill.can_encrypt?
      redirect_to skill_path(@skill), alert: t('skills.flash.cannot_encrypt')
      return
    end

    # Simple encryption simulation - in real scenario, this would:
    # 1. Encrypt the source_data
    # 2. Generate checksum
    # 3. Create SkillVersion record
    # 4. Update skill status to 'protected'
    
    @skill.transaction do
      # Create version record
      @skill.skill_versions.create!(
        version: @skill.version,
        content: @skill.source_data,
        checksum: Digest::SHA256.hexdigest(@skill.source_data.to_json),
        release_notes: "Initial encrypted version",
        published_at: Time.current
      )
      
      # Mark as encrypted
      @skill.update!(encrypted: true, status: 'protected')
    end

    redirect_to skill_path(@skill), notice: t('skills.flash.encrypted')
  rescue => e
    redirect_to skill_path(@skill), alert: t('skills.flash.encrypt_failed', error: e.message)
  end

  private

  def set_skill
    @skill = current_user.skills.find(params[:id])
  end

  def create_zip_from_files(files)
    require 'zip'
    require 'tempfile'

    # Filter out blank entries (Rails inserts a hidden empty input for multi-file fields)
    real_files = files.select { |f| f.respond_to?(:original_filename) && f.original_filename.present? }

    temp_zip = Tempfile.new(['skill', '.zip'])
    Zip::File.open(temp_zip.path, Zip::File::CREATE) do |zipfile|
      real_files.each do |file|
        # Strip the outer folder name (first path component)
        parts = file.original_filename.split('/')
        relative_path = parts.length > 1 ? parts[1..].join('/') : parts[0]
        next if relative_path.blank?
        zipfile.get_output_stream(relative_path) { |f| f.write(file.read) }
      end
    end

    ActionDispatch::Http::UploadedFile.new(
      tempfile: temp_zip,
      filename: 'skill.zip',
      type: 'application/zip'
    )
  end

  def skill_params
    params.require(:skill).permit(:name, :description, :version, :status)
  end

  def extract_file_list_from_zip(uploaded_zip)
    return nil unless uploaded_zip&.respond_to?(:path)

    require 'zip'
    files = []

    Zip::File.open(uploaded_zip.path) do |zip_file|
      entries = zip_file.reject(&:directory?)
      top_dirs = entries.map { |e| e.name.split('/').first }.uniq
      strip_prefix = top_dirs.length == 1 ? "#{top_dirs.first}/" : nil

      entries.each do |entry|
        path = strip_prefix ? entry.name.sub(strip_prefix, '') : entry.name
        next if path.empty?
        files << { path: path, size: entry.size }
      end
    end

    files
  rescue => e
    Rails.logger.error("Failed to extract file list: #{e.message}")
    nil
  end
end