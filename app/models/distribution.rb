class Distribution < ApplicationRecord
  belongs_to :user

  validates :name, presence: true
  validates :package_name, presence: true, format: { with: /\A[A-Za-z][A-Za-z0-9]*\z/, message: "must start with letter and contain only letters/numbers" }
  validates :product_name, presence: true

  def skill_ids
    (config || {})['skill_ids'] || []
  end

  def skill_ids=(ids)
    self.config ||= {}
    self.config['skill_ids'] = ids.is_a?(Array) ? ids.compact.reject(&:blank?) : []
  end
  
  def skills
    Skill.where(id: skill_ids)
  end
end
