FactoryBot.define do
  factory :product do
    sequence(:title) { |n| "Product #{n}" }
    description { "Sample product description" }
    quantity { 10 }
    association :supplier
    supplied_by { supplier.id }
  end
end
