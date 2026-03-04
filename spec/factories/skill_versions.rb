FactoryBot.define do
  factory :skill_version do

    association :skill
    version { "MyString" }
    content { "MyText" }
    checksum { "MyString" }
    release_notes { "MyText" }
    published_at { Time.current }

  end
end
