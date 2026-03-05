class SkillVirusTotalRescanJob < ApplicationJob
  queue_as :default

  def perform
    Skill.public_skills.hub_active.find_each do |skill|
      latest_version = skill.latest_version
      next unless latest_version

      SkillSafetyVirusTotalJob.perform_later(skill.id, latest_version.id)
    end
  end
end
