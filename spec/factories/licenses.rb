FactoryBot.define do
  factory :license do

    association :license_plan
    key { "#{SecureRandom.hex(2).upcase}-#{SecureRandom.hex(2).upcase}-#{SecureRandom.hex(2).upcase}-#{SecureRandom.hex(2).upcase}" }
    status { "unused" }
    device_limit { 5 }
    activated_at { nil }
    expires_at { nil }

  end
end
