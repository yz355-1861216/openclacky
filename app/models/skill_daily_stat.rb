class SkillDailyStat < ApplicationRecord
  belongs_to :skill

  validates :date, presence: true
  validates :date, uniqueness: { scope: :skill_id }

  scope :for_date_range, ->(start_date, end_date) { where(date: start_date..end_date) }
  scope :recent, ->(days = 30) { where('date >= ?', days.days.ago.to_date) }
end
