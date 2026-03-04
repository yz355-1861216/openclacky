class LicensePlansController < ApplicationController
  before_action :authenticate_user!
  before_action :set_license_plan, only: [:show, :edit, :update, :destroy]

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

  def new
    @license_plan = current_user.license_plans.build
    @available_skills = current_user.skills.where(encrypted: true)
  end

  def create
    @license_plan = current_user.license_plans.build(license_plan_params)
    
    if @license_plan.save
      redirect_to license_plan_path(@license_plan), notice: t('license_plans.flash.created')
    else
      @available_skills = current_user.skills.where(encrypted: true)
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @available_skills = current_user.skills.where(encrypted: true)
  end

  def update
    if @license_plan.update(license_plan_params)
      redirect_to license_plan_path(@license_plan), notice: t('license_plans.flash.updated')
    else
      @available_skills = current_user.skills.where(encrypted: true)
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @license_plan.destroy
    redirect_to license_plans_path, notice: t('license_plans.flash.deleted')
  end

  private

  def set_license_plan
    @license_plan = current_user.license_plans.find(params[:id])
  end

  def license_plan_params
    params.require(:license_plan).permit(:name, :plan_type, :price, :seats, :validity_days, skill_ids: []).tap do |whitelisted|
      if params[:license_plan][:skill_ids].present?
        whitelisted[:skill_ids] = params[:license_plan][:skill_ids].reject(&:blank?)
      end
    end
  end
end
