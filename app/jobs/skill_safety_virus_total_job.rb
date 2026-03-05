class SkillSafetyVirusTotalJob < ApplicationJob
  queue_as :default

  def perform(skill_id, skill_version_id)
    skill = Skill.find(skill_id)
    skill_version = SkillVersion.find(skill_version_id)

    service = VirusTotalScanService.new(skill, skill_version)
    result = service.call

    if result[:result] == 'pending'
      # Schedule a check in 5 minutes
      SkillSafetyVirusTotalCheckJob.set(wait: 5.minutes).perform_later(skill_id, skill_version_id, result[:scan_id])
    end
  end
end

class SkillSafetyVirusTotalCheckJob < ApplicationJob
  queue_as :default
  retry_on StandardError, wait: 5.minutes, attempts: 12

  def perform(skill_id, skill_version_id, scan_id)
    skill = Skill.find(skill_id)
    skill_version = SkillVersion.find(skill_version_id)

    service = VirusTotalScanService.new(skill, skill_version)
    result = service.check_results(scan_id)

    # If still pending, retry will be triggered automatically
    raise "Scan still pending" if result.nil?
  end
end
