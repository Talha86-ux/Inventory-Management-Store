require "rails_helper"

RSpec.describe Order, type: :model do
  it "assigns the next invoice number when one is not provided" do
    create(:order, invoice_no: 40)
    order = build(:order, invoice_no: nil)

    expect(order.save).to eq(true)
    expect(order.invoice_no).to eq(41)
  end

  it "is invalid when line item quantity is greater than product stock" do
    product = create(:product, title: "Gloves", quantity: 2)
    order = build(:order)
    order.line_items.build(product: product.id, price: 10, quantity: 10, currency: "PKR")

    expect(order).not_to be_valid
    expect(order.errors[:base]).to include("Gloves only has 2 in stock")
  end
end
