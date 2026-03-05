FactoryBot.define do
  factory :skill_safety_report do

    association :skill
    association :skill_version
    scanner { "MyString" }
    result { "MyString" }
    raw_data { nil }
    scanned_at { Time.current }

  end
end
