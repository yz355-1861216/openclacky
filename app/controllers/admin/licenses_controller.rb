module Admin
  class LicensesController < BaseController
    before_action :set_license, only: [:show, :destroy, :revoke]

    def index
      @licenses = License.joins(:license_plan)
                         .includes(license_plan: :user)
                         .order(created_at: :desc)
                         .page(params[:page])
                         .per(20)

      if params[:user_id].present?
        @licenses = @licenses.where(license_plans: { user_id: params[:user_id] })
      end

      if params[:status].present?
        @licenses = @licenses.where(status: params[:status])
      end

      if params[:plan_id].present?
        @licenses = @licenses.where(license_plan_id: params[:plan_id])
      end

      @stats = {
        total: License.count,
        unused: License.where(status: 'unused').count,
        active: License.where(status: 'active').count,
        expired: License.where(status: 'expired').count
      }
      @users = User.order(:name)
      @license_plans = LicensePlan.order(:name)
    end

    def show
    end

    def new
      @license_plans = LicensePlan.includes(:user).order(created_at: :desc)
      @selected_plan = LicensePlan.find_by(id: params[:license_plan_id])
    end

    def create
      @license_plan = LicensePlan.find(params[:license][:license_plan_id])
      count = params[:license][:count].to_i
      count = [[count, 1].max, 1000].min

      created_count = 0
      count.times do
        @license_plan.licenses.create!(
          device_limit: @license_plan.seats,
          status: 'unused'
        )
        created_count += 1
      end

      redirect_to admin_license_plan_path(@license_plan), notice: t('admin.licenses.flash.created', count: created_count)
    rescue => e
      redirect_to admin_licenses_path, alert: "Failed to generate licenses: #{e.message}"
    end

    def destroy
      @license.destroy
      redirect_to admin_licenses_path, notice: t('admin.licenses.flash.deleted')
    end

    def revoke
      @license.update!(status: 'expired')
      redirect_to admin_license_path(@license), notice: t('admin.licenses.flash.revoked')
    end

    private

    def set_license
      @license = License.find(params[:id])
    end
  end
end
