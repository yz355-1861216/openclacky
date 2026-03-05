class LicensePlansController < ApplicationController
  before_action :authenticate_user!
  before_action :set_license_plan, only: [:show]

  def index
    @license_plans = current_user.license_plans.order(created_at: :desc).page(params[:page]).per(20)
    @stats = {
      total: current_user.license_plans.count,
      annual: current_user.license_plans.where(plan_type: 'annual').count,
      trial: current_user.license_plans.where(plan_type: 'trial').count
    }
  end

  def show
    @licenses = @license_plan.licenses.includes(:activated_devices).order(created_at: :desc).page(params[:page]).per(20)
  end

  private

  def set_license_plan
    @license_plan = current_user.license_plans.find(params[:id])
  end
end
