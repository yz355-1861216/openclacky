class My::SkillVersionsController < ApplicationController
  before_action :require_authentication

  def new
    @skill = Current.user.skills.find(params[:skill_id])
  end

  def create
    @skill = Current.user.skills.find(params[:skill_id])
    uploaded_file = params[:skill_zip]

    unless uploaded_file
      redirect_to new_my_skill_version_path(@skill), alert: t('my.skills.new.no_file')
      return
    end

    service = SkillUploadService.new(Current.user, uploaded_file)
    result = service.call

    if result
      SkillAuditLog.log(actor: Current.user, action: 'skill_version.create', target: result)
      redirect_to my_skill_path(@skill), notice: t('hub_skills.flash.uploaded')
    else
      flash.now[:alert] = service.errors.first
      render :new, status: :unprocessable_entity
    end
  end
end
