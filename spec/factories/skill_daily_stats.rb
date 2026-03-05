FactoryBot.define do
  factory :skill_daily_stat do

    association :skill
    date { Date.today }
    download_count { 1 }

  end
end
