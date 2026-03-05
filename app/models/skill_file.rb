class SkillFile < ApplicationRecord
  belongs_to :skill_version

  validates :path, presence: true
  validates :path, uniqueness: { scope: :skill_version_id }
end
