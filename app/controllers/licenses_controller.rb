class LicensesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_license, only: [:show, :destroy]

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

  def new
    @license_plan = current_user.license_plans.find(params[:license_plan_id])
    @license = @license_plan.licenses.build
  end

  def create
    @license_plan = current_user.license_plans.find(params[:license][:license_plan_id])
    count = params[:license][:count].to_i || 1
    count = [[count, 1].max, 100].min # Limit between 1 and 100
    
    created_licenses = []
    count.times do
      license = @license_plan.licenses.create!(
        device_limit: @license_plan.seats,
        status: 'unused'
      )
      created_licenses << license
    end
    
    redirect_to license_plan_path(@license_plan), notice: "Successfully generated #{created_licenses.count} license key(s)."
  rescue => e
    redirect_to license_plan_path(@license_plan), alert: "Failed to generate licenses: #{e.message}"
  end

  def destroy
    @license.destroy
    redirect_to licenses_path, notice: 'License revoked successfully.'
  end

  private

  def set_license
    @license = License.joins(:license_plan)
                     .where(license_plans: { user_id: current_user.id })
                     .find(params[:id])
  end
end
