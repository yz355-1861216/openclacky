class TrendingCalculatorService
  DECAY_DAYS = 7
  DECAY_FACTOR = 0.8

  def call
    compute_time = Time.current
    trending_skills = []

    Skill.public_skills.hub_active.find_each do |skill|
      score = calculate_score(skill)
      trending_skills << { skill: skill, score: score } if score > 0
    end

    # Sort by score and assign ranks
    trending_skills.sort_by! { |item| -item[:score] }

    # Save snapshots
    SkillTrendingSnapshot.transaction do
      trending_skills.each_with_index do |item, index|
        SkillTrendingSnapshot.create!(
          skill: item[:skill],
          score: item[:score],
          rank: index + 1,
          computed_at: compute_time
        )
      end
    end

    # Clean up old snapshots (keep last 30 days)
    SkillTrendingSnapshot.where('computed_at < ?', 30.days.ago).delete_all

    trending_skills.size
  end

  private

  def calculate_score(skill)
    stats = skill.skill_daily_stats.recent(DECAY_DAYS).order(:date)
    return 0 if stats.empty?

    score = 0.0
    stats.each_with_index do |stat, index|
      days_ago = DECAY_DAYS - index
      weight = DECAY_FACTOR ** days_ago
      score += stat.download_count * weight
    end

    score
  end
end
