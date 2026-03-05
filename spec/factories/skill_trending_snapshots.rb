FactoryBot.define do
  factory :skill_trending_snapshot do

    association :skill
    score { 9.99 }
    rank { 1 }
    computed_at { Time.current }

  end
end
