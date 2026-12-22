FactoryBot.define do
  factory :company do
    sequence(:name) { |n| "Company #{n}" }
    business_domain { "Electronics" }
    association :user, factory: [:user, :admin]
    assign_manager { nil }

    trait :with_manager do
      transient do
        manager { association :user, :manager }
      end

      assign_manager { manager.id }
    end
  end
end
