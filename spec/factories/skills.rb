FactoryBot.define do
  factory :skill do

    association :user
    name { "Test Skill" }
    description { "A test skill description" }
    status { "draft" }
    encrypted { false }
    version { "1.0.0" }
    source_data { { "prompt" => "Test prompt", "config" => {} } }
    metadata { {} }

  end
end
