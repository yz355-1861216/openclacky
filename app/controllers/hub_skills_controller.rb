class HubSkillsController < ApplicationController
  def index
    @skills = SkillSearchService.new(
      query: params[:q],
      sort: params[:sort] || 'newest',
      highlighted_only: params[:highlighted] == '1',
      safe_only: params[:safe] != '0'
    ).call.page(params[:page]).per(30)

    render :index
  end

  def show
    @skill = Skill.public_skills.hub_active.find_by!(slug: params[:id])
    @skill_version = @skill.latest_version
    @badges = @skill.active_badges
  end

  def versions
    @skill = Skill.public_skills.hub_active.find_by!(slug: params[:id])
    @versions = @skill.skill_versions.order(created_at: :desc)
  end

  def version_detail
    @skill = Skill.public_skills.hub_active.find_by!(slug: params[:id])
    @skill_version = @skill.skill_versions.find(params[:version_id])
    @files = @skill_version.skill_files.order(:path)
  end

  def download
    @skill = Skill.public_skills.find_by!(slug: params[:id])

    service = SkillDownloadService.new(
      @skill,
      user: Current.user,
      ip_address: request.remote_ip
    )

    if service.call
      redirect_to service.skill_version.zip_download_url, allow_other_host: true
    else
      redirect_to hub_skill_path(@skill), alert: service.errors.first
    end
  end
end
