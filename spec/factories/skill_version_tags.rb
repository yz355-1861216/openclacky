FactoryBot.define do
  factory :skill_version_tag do

    association :skill
    association :skill_version
    name { "MyString" }

  end
end
