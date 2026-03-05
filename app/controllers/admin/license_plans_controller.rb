module Admin
  class LicensePlansController < BaseController
    before_action :set_license_plan, only: [:show, :edit, :update, :destroy, :duplicate]

    def index
      @license_plans = LicensePlan.includes(:user, :licenses)
                                  .order(created_at: :desc)
                                  .page(params[:page])
                                  .per(20)

      if params[:user_id].present?
        @license_plans = @license_plans.where(user_id: params[:user_id])
      end

      if params[:q].present?
        @license_plans = @license_plans.where("name ILIKE ?", "%#{params[:q]}%")
      end

      @total_count = LicensePlan.count
      @annual_count = LicensePlan.where(plan_type: 'annual').count
      @trial_count = LicensePlan.where(plan_type: 'trial').count
      @users = User.order(:name)
    end

    def show
      @licenses = @license_plan.licenses.includes(:activated_devices).order(created_at: :desc).page(params[:page]).per(20)
    end

    def new
      @license_plan = LicensePlan.new
      @users = User.order(:name)
      @available_skills = Skill.where(encrypted: true)
    end

    def create
      @license_plan = LicensePlan.new(license_plan_params)

      if @license_plan.save
        redirect_to admin_license_plan_path(@license_plan), notice: t('admin.license_plans.flash.created')
      else
        @users = User.order(:name)
        @available_skills = Skill.where(encrypted: true)
        render :new, status: :unprocessable_entity
      end
    end

    def edit
      @users = User.order(:name)
      @available_skills = Skill.where(encrypted: true)
    end

    def update
      if @license_plan.update(license_plan_params)
        redirect_to admin_license_plan_path(@license_plan), notice: t('admin.license_plans.flash.updated')
      else
        @users = User.order(:name)
        @available_skills = Skill.where(encrypted: true)
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @license_plan.destroy
      redirect_to admin_license_plans_path, notice: t('admin.license_plans.flash.deleted')
    end

    def duplicate
      new_plan = @license_plan.dup
      new_plan.name = "#{@license_plan.name} (Copy)"
      if new_plan.save
        redirect_to admin_license_plan_path(new_plan), notice: t('admin.license_plans.flash.duplicated')
      else
        redirect_to admin_license_plans_path, alert: t('admin.license_plans.flash.duplicate_failed')
      end
    end

    private

    def set_license_plan
      @license_plan = LicensePlan.find(params[:id])
    end

    def license_plan_params
      params.require(:license_plan).permit(:name, :plan_type, :price, :seats, :validity_days, :user_id, skill_ids: []).tap do |whitelisted|
        if params[:license_plan][:skill_ids].present?
          whitelisted[:skill_ids] = params[:license_plan][:skill_ids].reject(&:blank?)
        end
      end
    end
  end
end
