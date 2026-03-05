class LicensesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_license, only: [:show]

  def index
    @licenses = License.joins(:license_plan)
                       .where(license_plans: { user_id: current_user.id })
                       .includes(:license_plan, :activated_devices)
                       .order(created_at: :desc)
                       .page(params[:page])
                       .per(20)

    @stats = {
      total: License.joins(:license_plan).where(license_plans: { user_id: current_user.id }).count,
      unused: License.joins(:license_plan).where(license_plans: { user_id: current_user.id }, status: 'unused').count,
      active: License.joins(:license_plan).where(license_plans: { user_id: current_user.id }, status: 'active').count,
      expired: License.joins(:license_plan).where(license_plans: { user_id: current_user.id }, status: 'expired').count
    }
  end

  def show
  end

  private

  def set_license
    @license = License.joins(:license_plan)
                     .where(license_plans: { user_id: current_user.id })
                     .find(params[:id])
  end
end
