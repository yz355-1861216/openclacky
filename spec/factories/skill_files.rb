FactoryBot.define do
  factory :skill_file do

    association :skill_version
    path { "MyString" }
    content_type { "MyString" }
    size { 1 }
    content { "MyText" }

  end
end
