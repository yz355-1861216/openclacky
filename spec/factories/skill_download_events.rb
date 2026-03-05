FactoryBot.define do
  factory :skill_download_event do

    association :skill
    association :skill_version
    association :user
    ip_address { "MyString" }
    downloaded_at { Time.current }
    processed { true }

  end
end
