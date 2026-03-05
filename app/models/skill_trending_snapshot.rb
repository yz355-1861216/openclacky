class SkillTrendingSnapshot < ApplicationRecord
  belongs_to :skill

  validates :score, :rank, :computed_at, presence: true

  scope :latest, -> { where(computed_at: maximum(:computed_at)) }
  scope :top, ->(limit = 10) { latest.order(rank: :asc).limit(limit) }
end
