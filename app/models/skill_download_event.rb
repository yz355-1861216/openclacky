class SkillDownloadEvent < ApplicationRecord
  belongs_to :skill
  belongs_to :skill_version
  belongs_to :user, optional: true

  validates :downloaded_at, presence: true

  scope :unprocessed, -> { where(processed: false) }
  scope :for_date, ->(date) { where('DATE(downloaded_at) = ?', date) }
end
