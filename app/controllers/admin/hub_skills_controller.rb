class Admin::HubSkillsController < Admin::BaseController
  def index
    # Start with all skills (including private and soft-deleted)
    @skills = Skill.with_deleted
                   .includes(:user, :skill_badges)
                   .order(created_at: :desc)

    # Filter by visibility
    if params[:visibility].present?
      @skills = @skills.where(visibility: params[:visibility])
    end

    # Filter by safety status
    if params[:safety_status].present?
      @skills = @skills.where(safety_status: params[:safety_status])
    end

    # Filter by hub status
    if params[:hub_status].present?
      @skills = @skills.where(hub_status: params[:hub_status])
    end

    # Filter by user
    if params[:user_id].present?
      @skills = @skills.where(user_id: params[:user_id])
    end

    # Search by slug or name
    if params[:q].present?
      @skills = @skills.where("slug ILIKE ? OR name ILIKE ?", "%#{params[:q]}%", "%#{params[:q]}%")
    end

    @skills = @skills.page(params[:page]).per(30)

    # Stats for dashboard
    @stats = {
      total: Skill.with_deleted.count,
      public: Skill.with_deleted.where(visibility: 'public').count,
      private: Skill.with_deleted.where(visibility: 'private').count,
      quarantined: Skill.with_deleted.where(hub_status: 'quarantined').count,
      suspicious: Skill.with_deleted.where(safety_status: 'suspicious').count
    }
  end

  def new
  end

  def create
    uploaded_zip  = params[:skill_zip]
    uploaded_files = params[:skill_files]

    if uploaded_zip || uploaded_files
      if uploaded_files.present?
        uploaded_zip = create_zip_from_files(uploaded_files)
      end

      service = SkillUploadService.new(
        Current.administrator,
        uploaded_zip,
        slug_override:    params[:slug].presence,
        name_override:    params[:name].presence,
        version_override: params[:version].presence,
        changelog:        params[:changelog].presence
      )
      @skill = service.call

      if @skill
        visibility = params[:visibility] || 'public'
        @skill.update!(visibility: visibility)
        SkillAuditLog.log(actor: Current.administrator, action: 'admin.skill.create', target: @skill)
        redirect_to admin_hub_skill_path(@skill), notice: t('admin.hub_skills.flash.uploaded')
      else
        flash.now[:alert] = service.errors.first
        render :new, status: :unprocessable_entity
      end
    else
      flash.now[:alert] = t('admin.hub_skills.new.no_file_error')
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @skill = Skill.with_deleted.find(params[:id])
    @badges = @skill.skill_badges.includes(:granted_by)
    @safety_reports = @skill.skill_safety_reports.order(scanned_at: :desc).limit(10)
    @versions = @skill.skill_versions.includes(:skill_files).order(created_at: :desc)
  end

  def edit
    @skill = Skill.with_deleted.find(params[:id])
  end

  def update
    @skill = Skill.with_deleted.find(params[:id])
    if @skill.update(skill_params)
      SkillAuditLog.log(actor: Current.administrator, action: 'admin.skill.update', target: @skill)
      redirect_to admin_hub_skill_path(@skill), notice: t('admin.hub_skills.flash.updated')
    else
      flash.now[:alert] = @skill.errors.full_messages.join(', ')
      render :edit, status: :unprocessable_entity
    end
  end

  def grant_badge
    @skill = Skill.with_deleted.find(params[:id])
    badge_type = params[:badge_type]

    @skill.skill_badges.create!(
      badge_type: badge_type,
      granted_by_id: Current.administrator.id,
      granted_at: Time.current
    )

    SkillAuditLog.log(
      actor: Current.administrator,
      action: 'admin.skill.grant_badge',
      target: @skill,
      metadata: { badge_type: badge_type }
    )

    redirect_to admin_hub_skill_path(@skill), notice: t('admin.hub_skills.flash.badge_granted')
  end

  def revoke_badge
    @skill = Skill.with_deleted.find(params[:id])
    badge = @skill.skill_badges.active.find_by!(badge_type: params[:badge_type])
    badge.update!(revoked_at: Time.current)

    SkillAuditLog.log(
      actor: Current.administrator,
      action: 'admin.skill.revoke_badge',
      target: @skill,
      metadata: { badge_type: params[:badge_type] }
    )

    redirect_to admin_hub_skill_path(@skill), notice: t('admin.hub_skills.flash.badge_revoked')
  end

  def hide
    @skill = Skill.with_deleted.find(params[:id])
    @skill.update!(hub_status: 'hidden')
    SkillAuditLog.log(actor: Current.administrator, action: 'admin.skill.hide', target: @skill)
    redirect_to admin_hub_skill_path(@skill), notice: t('admin.hub_skills.flash.hidden')
  end

  def unhide
    @skill = Skill.with_deleted.find(params[:id])
    @skill.update!(hub_status: 'active')
    SkillAuditLog.log(actor: Current.administrator, action: 'admin.skill.unhide', target: @skill)
    redirect_to admin_hub_skill_path(@skill), notice: t('admin.hub_skills.flash.unhidden')
  end

  def hard_delete
    @skill = Skill.with_deleted.find(params[:id])
    slug = @skill.slug
    owner = @skill.user
    @skill.skill_versions.destroy_all
    @skill.destroy!
    SkillReservedSlug.reserve(slug, owner) if slug.present?
    SkillAuditLog.log(
      actor: Current.administrator,
      action: 'admin.skill.hard_delete',
      metadata: { skill_id: params[:id], slug: slug }
    )
    redirect_to admin_hub_skills_path, notice: t('admin.hub_skills.flash.deleted')
  end

  def transfer_ownership
    @skill = Skill.with_deleted.find(params[:id])
    new_owner = User.find(params[:user_id])

    old_owner_id = @skill.user_id
    @skill.update!(user: new_owner)
    SkillAuditLog.log(
      actor: Current.administrator,
      action: 'admin.skill.transfer_ownership',
      target: @skill,
      metadata: { from_user_id: old_owner_id, to_user_id: new_owner.id }
    )

    redirect_to admin_hub_skill_path(@skill), notice: 'Ownership transferred'
  end

  private

  def skill_params
    params.require(:skill).permit(:visibility, :hub_status, :safety_status, :name, :description, :emoji, :homepage)
  end

  def create_zip_from_files(files)
    require 'zip'
    require 'tempfile'

    real_files = files.select { |f| f.respond_to?(:original_filename) && f.original_filename.present? }

    temp_zip = Tempfile.new(['skill', '.zip'])
    Zip::File.open(temp_zip.path, Zip::File::CREATE) do |zipfile|
      real_files.each do |file|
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
        next if path.blank?
        files << { path: path, size: entry.size }
      end
    end

    files
  rescue => e
    nil
  end
end
