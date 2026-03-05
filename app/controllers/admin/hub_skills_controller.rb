class Admin::HubSkillsController < Admin::BaseController
  def index
    @skills = Skill.with_deleted
                   .public_skills
                   .order(created_at: :desc)
                   .page(params[:page]).per(30)

    if params[:safety_status].present?
      @skills = @skills.where(safety_status: params[:safety_status])
    end

    if params[:hub_status].present?
      @skills = @skills.where(hub_status: params[:hub_status])
    end
  end

  def new
  end

  def create
    uploaded_file = params[:skill_zip]
    visibility = params[:visibility] || 'public'

    service = SkillUploadService.new(Current.administrator, uploaded_file)
    @skill = service.call

    if @skill
      @skill.update!(visibility: visibility)
      SkillAuditLog.log(actor: Current.administrator, action: 'admin.skill.create', target: @skill)
      redirect_to admin_hub_skill_path(@skill), notice: t('hub_skills.flash.uploaded')
    else
      flash.now[:alert] = service.errors.first
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @skill = Skill.with_deleted.find(params[:id])
    @badges = @skill.skill_badges.includes(:granted_by)
    @safety_reports = @skill.skill_safety_reports.order(scanned_at: :desc).limit(10)
  end

  def edit
    @skill = Skill.with_deleted.find(params[:id])
  end

  def update
    @skill = Skill.with_deleted.find(params[:id])
    if @skill.update(skill_params)
      SkillAuditLog.log(actor: Current.administrator, action: 'admin.skill.update', target: @skill)
      redirect_to admin_hub_skill_path(@skill), notice: 'Skill updated'
    else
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

    redirect_to admin_hub_skill_path(@skill), notice: t('hub_skills.flash.badge_granted')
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

    redirect_to admin_hub_skill_path(@skill), notice: t('hub_skills.flash.badge_revoked')
  end

  def hide
    @skill = Skill.with_deleted.find(params[:id])
    @skill.update!(hub_status: 'hidden')
    SkillAuditLog.log(actor: Current.administrator, action: 'admin.skill.hide', target: @skill)
    redirect_to admin_hub_skill_path(@skill), notice: t('hub_skills.flash.hidden')
  end

  def unhide
    @skill = Skill.with_deleted.find(params[:id])
    @skill.update!(hub_status: 'active')
    SkillAuditLog.log(actor: Current.administrator, action: 'admin.skill.unhide', target: @skill)
    redirect_to admin_hub_skill_path(@skill), notice: t('hub_skills.flash.unhidden')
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
    redirect_to admin_hub_skills_path, notice: t('hub_skills.flash.deleted')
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
end
