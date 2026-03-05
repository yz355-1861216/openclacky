class SkillVersionTag < ApplicationRecord
  belongs_to :skill
  belongs_to :skill_version

  validates :name, presence: true
  validates :name, uniqueness: { scope: :skill_id }
end
