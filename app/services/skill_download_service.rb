class SkillDownloadService
  attr_reader :skill, :skill_version, :user, :ip_address, :errors

  def initialize(skill, skill_version: nil, user: nil, ip_address: nil)
    @skill = skill
    @skill_version = skill_version || skill.latest_version
    @user = user
    @ip_address = ip_address
    @errors = []
  end

  def call
    validate_permissions!
    check_deduplication!
    record_download_event!

    @skill_version
  rescue => e
    @errors << e.message
    nil
  end

  private

  def validate_permissions!
    # Check if skill is publicly downloadable
    if skill.visibility == 'public'
      unless skill.publicly_downloadable?
        raise "Skill is not available for download (status: #{skill.hub_status}, safety: #{skill.safety_status})"
      end
    else
      # Private skill - check ownership
      unless skill.privately_downloadable?(user)
        raise "You don't have permission to download this skill"
      end
    end

    raise "Skill version not found" unless @skill_version
  end

  def check_deduplication!
    # Skip if same user/IP downloaded within last hour
    recent_cutoff = 1.hour.ago

    if user
      return if SkillDownloadEvent.exists?(
        skill: skill,
        user: user,
        downloaded_at: recent_cutoff..Time.current
      )
    elsif ip_address
      return if SkillDownloadEvent.exists?(
        skill: skill,
        ip_address: ip_address,
        downloaded_at: recent_cutoff..Time.current
      )
    end
  end

  def record_download_event!
    SkillDownloadEvent.create!(
      skill: skill,
      skill_version: @skill_version,
      user: user,
      ip_address: ip_address,
      downloaded_at: Time.current,
      processed: false
    )
  end
end
