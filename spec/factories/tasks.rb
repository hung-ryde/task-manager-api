FactoryBot.define do
  factory :task do
    title { Faker::Lorem.sentence(word_count: 4) }
    description { Faker::Lorem.paragraph }
    status { :todo }
    due_date { Faker::Date.forward(days: 30) }
    project
    assignee { nil }

    trait :assigned do
      association :assignee, factory: :user
    end
  end
end
