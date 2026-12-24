require "rails_helper"

RSpec.describe Order, type: :model do
  it "assigns the next invoice number when one is not provided" do
    create(:order, invoice_no: 40)
    order = build(:order, invoice_no: nil)

    expect(order.save).to eq(true)
    expect(order.invoice_no).to eq(41)
  end
end
