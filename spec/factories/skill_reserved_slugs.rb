FactoryBot.define do
  factory :skill_reserved_slug do

    slug { "MyString" }
    association :user
    reserved_until { Time.current }

  end
end
