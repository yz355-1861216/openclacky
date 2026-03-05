class Admin::SkillAuditLogsController < Admin::BaseController
  def index
    @logs = SkillAuditLog.recent.page(params[:page]).per(50)

    if params[:action_filter].present?
      @logs = @logs.where(action: params[:action_filter])
    end
  end
end
