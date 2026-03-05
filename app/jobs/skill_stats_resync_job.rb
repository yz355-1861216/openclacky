class SkillStatsResyncJob < ApplicationJob
  queue_as :default

  def perform
    Skill.find_each do |skill|
      total_downloads = skill.skill_daily_stats.sum(:download_count)
      skill.update_column(:download_count, total_downloads)
    end
  end
end
