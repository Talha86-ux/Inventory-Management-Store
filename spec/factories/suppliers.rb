FactoryBot.define do
  factory :supplier do
    sequence(:name) { |n| "Supplier #{n}" }
    sequence(:email) { |n| "supplier#{n}@example.com" }
    sequence(:cnic) { |n| "42101#{n.to_s.rjust(8, '0')}" }
    association :company
  end
end
