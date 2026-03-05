class SkillBadge < ApplicationRecord
  BADGE_TYPES = %w[official highlighted deprecated redaction_approved]

  belongs_to :skill
  belongs_to :granted_by, class_name: 'Administrator', foreign_key: 'granted_by_id'

  validates :badge_type, inclusion: { in: BADGE_TYPES }
  validates :granted_at, presence: true

  scope :active, -> { where(revoked_at: nil) }
  scope :by_type, ->(type) { where(badge_type: type) }
end
