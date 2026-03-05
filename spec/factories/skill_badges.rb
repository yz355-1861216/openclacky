FactoryBot.define do
  factory :skill_badge do

    association :skill
    badge_type { "MyString" }
    granted_by_id { nil }
    granted_at { Time.current }
    revoked_at { Time.current }

  end
end
