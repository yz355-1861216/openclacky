class SkillsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_skill, only: [:show, :edit, :update, :destroy, :encrypt]

  def index
    @skills = current_user.skills.order(created_at: :desc).page(params[:page]).per(20)
    @stats = {
      total: current_user.skills.count,
      draft: current_user.skills.by_status('draft').count,
      protected: current_user.skills.by_status('protected').count,
      published: current_user.skills.by_status('published').count
    }
  end

  def show
  end

  def new
    @skill = current_user.skills.build(status: 'draft', version: '1.0.0')
  end

  def create
    @skill = current_user.skills.build(skill_params)
    
    if @skill.save
      redirect_to skills_path, notice: t('skills.flash.created')
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @skill.update(skill_params)
      redirect_to skill_path(@skill), notice: t('skills.flash.updated')
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @skill.destroy
    redirect_to skills_path, notice: t('skills.flash.deleted')
  end

  def encrypt
    unless @skill.can_encrypt?
      redirect_to skill_path(@skill), alert: t('skills.flash.cannot_encrypt')
      return
    end

    # Simple encryption simulation - in real scenario, this would:
    # 1. Encrypt the source_data
    # 2. Generate checksum
    # 3. Create SkillVersion record
    # 4. Update skill status to 'protected'
    
    @skill.transaction do
      # Create version record
      @skill.skill_versions.create!(
        version: @skill.version,
        content: @skill.source_data,
        checksum: Digest::SHA256.hexdigest(@skill.source_data.to_json),
        release_notes: "Initial encrypted version",
        published_at: Time.current
      )
      
      # Mark as encrypted
      @skill.update!(encrypted: true, status: 'protected')
    end

    redirect_to skill_path(@skill), notice: t('skills.flash.encrypted')
  rescue => e
    redirect_to skill_path(@skill), alert: t('skills.flash.encrypt_failed', error: e.message)
  end

  private

  def set_skill
    @skill = current_user.skills.find(params[:id])
  end

  def skill_params
    params.require(:skill).permit(:name, :description, :version, :status, :source_data)
  end
end