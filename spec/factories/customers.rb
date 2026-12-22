FactoryBot.define do
  factory :customer do
    sequence(:name) { |n| "Customer #{n}" }
    sequence(:email) { |n| "customer#{n}@example.com" }
    sequence(:cnic) { |n| "35202#{n.to_s.rjust(8, '0')}" }
    association :company
  end
end
