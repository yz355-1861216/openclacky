class SkillReservedSlug < ApplicationRecord
  belongs_to :user, optional: true

  validates :slug, presence: true, uniqueness: true
  validates :reserved_until, presence: true

  scope :active, -> { where('reserved_until > ?', Time.current) }
  scope :expired, -> { where('reserved_until <= ?', Time.current) }

  def self.reserve(slug, user, days: 90)
    create!(
      slug: slug,
      user: user,
      reserved_until: days.days.from_now
    )
  end

  def expired?
    reserved_until <= Time.current
  end
end
