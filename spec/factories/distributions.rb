FactoryBot.define do
  factory :distribution do

    association :user
    name { "MyString" }
    package_name { "MyString" }
    product_name { "MyString" }
    logo_url { "MyString" }
    support_contact { "MyString" }
    update_source { "MyString" }
    config { nil }

  end
end
