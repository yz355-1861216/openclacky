class LicensePlan < ApplicationRecord
  belongs_to :user
  has_many :licenses, dependent: :destroy

  validates :name, presence: true
  validates :plan_type, inclusion: { in: %w[annual trial] }
  validates :validity_days, presence: true, numericality: { greater_than: 0 }
  validates :seats, numericality: { greater_than: 0 }

  def trial?
    plan_type == 'trial'
  end

  def annual?
    plan_type == 'annual'
  end
  
  def skill_ids
    super || []
  end

  def skill_ids=(ids)
    super(ids.is_a?(Array) ? ids.compact.reject(&:blank?).map(&:to_s) : [])
  end
  
  def skills
    Skill.where(id: self.skill_ids)
  end
end
