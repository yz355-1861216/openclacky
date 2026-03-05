FactoryBot.define do
  factory :skill_audit_log do

    actor_id { nil }
    actor_type { "MyString" }
    action { "MyString" }
    target_type { "MyString" }
    target_id { nil }
    metadata { nil }

  end
end
