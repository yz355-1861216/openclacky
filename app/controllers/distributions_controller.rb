class DistributionsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_distribution, only: [:show, :edit, :update, :destroy, :generate_package]

  def index
    @distributions = current_user.distributions.order(created_at: :desc).page(params[:page]).per(20)
    @stats = {
      total: current_user.distributions.count,
      with_skills: current_user.distributions.where("jsonb_array_length(config->'skill_ids') > 0").count
    }
  end

  def show
    @skills = Skill.where(id: @distribution.skill_ids)
  end

  def new
    @distribution = current_user.distributions.build
    @available_skills = current_user.skills.where(encrypted: true)
  end

  def create
    @distribution = current_user.distributions.build(distribution_params)
    
    if @distribution.save
      redirect_to distributions_path, notice: t('distributions.flash.created')
    else
      @available_skills = current_user.skills.where(encrypted: true)
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @available_skills = current_user.skills.where(encrypted: true)
  end

  def update
    if @distribution.update(distribution_params)
      redirect_to distribution_path(@distribution), notice: t('distributions.flash.updated')
    else
      @available_skills = current_user.skills.where(encrypted: true)
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @distribution.destroy
    redirect_to distributions_path, notice: t('distributions.flash.deleted')
  end

  def generate_package
    # Simulate package generation - in production this would:
    # 1. Bundle selected skills
    # 2. Generate installer with branding
    # 3. Create distribution package
    # 4. Return download link
    
    if @distribution.skill_ids.empty?
      redirect_to distribution_path(@distribution), alert: 'Please add at least one skill before generating package.'
      return
    end
    
    # Simulate package generation success
    redirect_to distribution_path(@distribution), notice: t('distributions.flash.package_generated')
  end

  private

  def set_distribution
    @distribution = current_user.distributions.find(params[:id])
  end

  def distribution_params
    params.require(:distribution).permit(:name, :package_name, :product_name, :logo_url, :support_contact, :update_source, skill_ids: []).tap do |whitelisted|
      # Handle skill_ids array from checkboxes
      if params[:distribution][:skill_ids].present?
        whitelisted[:skill_ids] = params[:distribution][:skill_ids].reject(&:blank?)
      end
    end
  end
end
