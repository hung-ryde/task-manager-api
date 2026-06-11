FactoryBot.define do
  factory :user do
    name { Faker::Name.name }
    email { Faker::Internet.unique.email }
    role { :member }
    transient do
      token { SecureRandom.hex(16) }
    end

    after(:build) do |user, evaluator|
      user.api_token = evaluator.token
    end

    trait :admin do
      role { :admin }
    end
  end
end
