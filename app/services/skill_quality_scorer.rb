class SkillQualityScorer
  TEMPLATE_MARKERS = [
    'lorem ipsum',
    'todo',
    'placeholder',
    'example skill',
    'your skill name here'
  ]

  MIN_DESCRIPTION_LENGTH = 50
  MIN_DOC_LENGTH = 200

  attr_reader :skill, :skill_version

  def initialize(skill, skill_version)
    @skill = skill
    @skill_version = skill_version
  end

  def call
    score = 0
    reasons = []

    # Check SKILL.md content
    skill_md = skill_version.skill_files.find_by(path: 'SKILL.md')
    return { result: 'reject', reason: 'SKILL.md not found' } unless skill_md

    content = skill_md.content.downcase

    # Check for template markers
    if TEMPLATE_MARKERS.any? { |marker| content.include?(marker) }
      return { result: 'quarantine', reason: 'Contains template markers or placeholder text' }
    end

    # Check description length
    if skill.description.blank? || skill.description.length < MIN_DESCRIPTION_LENGTH
      reasons << 'Description too short'
      score -= 20
    end

    # Check documentation length
    if content.length < MIN_DOC_LENGTH
      reasons << 'Documentation too brief'
      score -= 15
    end

    # Check for structure (headings, lists)
    has_headings = content.match?(/^#+\s+/m)
    has_lists = content.match?(/^[\*\-]\s+/m)

    score += 10 if has_headings
    score += 5 if has_lists

    # Check for code examples
    has_code_blocks = content.match?(/```/)
    score += 10 if has_code_blocks

    # Check for generic descriptions
    generic_phrases = ['this is a skill', 'simple skill', 'basic skill']
    if generic_phrases.any? { |phrase| content.include?(phrase) }
      reasons << 'Generic description detected'
      score -= 10
    end

    # Determine result
    if score < -20
      { result: 'reject', reason: reasons.join(', ') }
    elsif score < 0
      { result: 'quarantine', reason: reasons.join(', ') }
    else
      { result: 'pass', reason: 'Quality check passed' }
    end
  end
end
