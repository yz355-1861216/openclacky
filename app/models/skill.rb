class Skill < ApplicationRecord
  # Existing associations
  belongs_to :user
  has_many :skill_versions, dependent: :destroy

  # New ClawHub associations
  has_many :skill_badges, dependent: :destroy
  has_many :skill_version_tags, dependent: :destroy
  has_many :skill_download_events, dependent: :destroy
  has_many :skill_daily_stats, dependent: :destroy
  has_many :skill_trending_snapshots, dependent: :destroy
  has_many :skill_safety_reports, dependent: :destroy

  serialize :source_data, coder: JSON

  # Existing validations
  validates :name, presence: true, length: { maximum: 255 }
  validates :status, inclusion: { in: %w[draft protected published] }
  validates :version, presence: true

  # New ClawHub validations
  validates :slug, format: { with: /\A[a-z0-9][a-z0-9\-]*\z/, allow_blank: true },
                   length: { minimum: 1, maximum: 50, allow_blank: true },
                   uniqueness: { allow_blank: true }
  validates :visibility, inclusion: { in: %w[public private] }
  validates :hub_status, inclusion: { in: %w[active hidden removed quarantined] }
  validates :safety_status, inclusion: { in: %w[pending scanning harmless suspicious malicious] }

  # Constants
  VISIBILITIES = %w[public private]
  HUB_STATUSES = %w[active hidden removed quarantined]
  SAFETY_STATUSES = %w[pending scanning harmless suspicious malicious]
  SLUG_FORMAT = /\A[a-z0-9][a-z0-9\-]*\z/

  # Soft delete
  default_scope { where(deleted_at: nil) }
  scope :with_deleted, -> { unscoped }

  # Existing scopes
  scope :by_status, ->(status) { where(status: status) }
  scope :encrypted, -> { where(encrypted: true) }
  scope :published, -> { where(status: 'published') }

  # New ClawHub scopes
  scope :public_skills, -> { where(visibility: 'public') }
  scope :private_skills, -> { where(visibility: 'private') }
  scope :hub_active, -> { where(hub_status: 'active') }
  scope :highlighted, -> { joins(:skill_badges).where(skill_badges: { badge_type: 'highlighted', revoked_at: nil }) }
  scope :by_newest, -> { order(created_at: :desc) }
  scope :by_updated, -> { order(updated_at: :desc) }
  scope :by_downloads, -> { order(download_count: :desc) }
  scope :search_by_text, ->(q) { where("search_vector @@ plainto_tsquery('simple', ?)", q) }

  # Existing methods
  def encrypted?
    encrypted
  end

  def can_encrypt?
    status == 'draft' && !encrypted
  end

  # New ClawHub methods
  def latest_version
    skill_version_tags.find_by(name: 'latest')&.skill_version
  end

  def active_badges
    skill_badges.where(revoked_at: nil)
  end

  def has_badge?(type)
    active_badges.exists?(badge_type: type)
  end

  def soft_delete!
    update!(deleted_at: Time.current, hub_status: 'removed')
  end

  def publicly_downloadable?
    visibility == 'public' && hub_status == 'active' && safety_status.in?(%w[harmless pending])
  end

  def privately_downloadable?(user)
    return false unless user
    self.user_id == user.id
  end
end
