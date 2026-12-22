FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "user#{n}@example.com" }
    sequence(:name) { |n| "User #{n}" }
    password { "password123" }
    password_confirmation { "password123" }
    role { "Manager" }

    trait :admin do
      role { "Admin" }
      sequence(:email) { |n| "admin#{n}@example.com" }
      sequence(:name) { |n| "Admin #{n}" }
    end

    trait :manager do
      role { "Manager" }
    end
  end
end
