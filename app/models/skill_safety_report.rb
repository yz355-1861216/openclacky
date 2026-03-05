class SkillSafetyReport < ApplicationRecord
  SCANNERS = %w[virustotal llm]
  RESULTS = %w[harmless suspicious malicious]

  belongs_to :skill
  belongs_to :skill_version

  validates :scanner, inclusion: { in: SCANNERS }
  validates :result, inclusion: { in: RESULTS }
  validates :scanned_at, presence: true

  scope :by_scanner, ->(scanner) { where(scanner: scanner) }
  scope :recent, -> { order(scanned_at: :desc) }
end
