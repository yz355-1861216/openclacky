FactoryBot.define do
  factory :activated_device do

    association :license
    device_id { "MyString" }
    device_info { nil }
    activated_at { Time.current }
    last_seen_at { Time.current }

  end
end
