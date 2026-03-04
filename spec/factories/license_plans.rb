FactoryBot.define do
  factory :license_plan do

    association :user
    name { "Professional Plan" }
    plan_type { "annual" }
    price { 99.99 }
    seats { 5 }
    validity_days { 365 }
    skill_ids { [] }

  end
end
