class SkillVersion < ApplicationRecord
  belongs_to :skill

  serialize :content, coder: JSON

  validates :version, presence: true
  validates :checksum, presence: true

  scope :published, -> { where.not(published_at: nil) }
  scope :latest, -> { order(published_at: :desc).first }

  def published?
    published_at.present?
  end
end
