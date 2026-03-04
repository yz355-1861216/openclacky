class Skill < ApplicationRecord
  belongs_to :user
  has_many :skill_versions, dependent: :destroy

  serialize :source_data, coder: JSON

  validates :name, presence: true, length: { maximum: 255 }
  validates :status, inclusion: { in: %w[draft protected published] }
  validates :version, presence: true

  scope :by_status, ->(status) { where(status: status) }
  scope :encrypted, -> { where(encrypted: true) }
  scope :published, -> { where(status: 'published') }

  def encrypted?
    encrypted
  end

  def can_encrypt?
    status == 'draft' && !encrypted
  end
end
