class Admin::SkillSafetyReportsController < Admin::BaseController
  def index
    @reports = SkillSafetyReport.recent.includes(:skill, :skill_version).page(params[:page]).per(30)
    @reports = @reports.where(result: params[:result]) if params[:result].present?
    @reports = @reports.where(scanner: params[:scanner]) if params[:scanner].present?
  end

  def show
    @report = SkillSafetyReport.find(params[:id])
    @skill = @report.skill
    @skill_version = @report.skill_version
  end
end
