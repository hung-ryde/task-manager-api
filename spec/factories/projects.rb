FactoryBot.define do
  factory :project do
    name { Faker::Company.catch_phrase }
    description { Faker::Lorem.paragraph }
    association :owner, factory: :user
  end
end
