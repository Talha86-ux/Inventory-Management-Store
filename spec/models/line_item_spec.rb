require "rails_helper"

RSpec.describe LineItem, type: :model do
  it "defaults currency to PKR" do
    line_item = LineItem.new

    expect(line_item.currency).to eq("PKR")
  end

  it "accepts Euro, Dollar, Pound, and PKR" do
    LineItem::CURRENCIES.each do |currency|
      line_item = LineItem.new(price: 10, quantity: 1, currency: currency)

      expect(line_item).to be_valid
    end
  end

  it "rejects an unsupported currency" do
    line_item = LineItem.new(price: 10, quantity: 1, currency: "JPY")

    expect(line_item).not_to be_valid
    expect(line_item.errors[:currency]).to be_present
  end
end
