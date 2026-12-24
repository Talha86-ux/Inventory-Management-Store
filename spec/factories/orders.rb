FactoryBot.define do
  factory :order do
    sequence(:invoice_no) { |n| 1000 + n }
    invoice_date { Date.current }
    tax { 5 }
    association :customer

    trait :with_line_item do
      after(:create) do |order|
        product = create(:product)
        order.line_items.create!(
          product: product.id.to_s,
          price: 25.5,
          currency: "PKR",
          quantity: 2
        )
      end
    end
  end
end
