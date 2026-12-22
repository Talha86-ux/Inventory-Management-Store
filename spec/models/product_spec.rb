require "rails_helper"

RSpec.describe Product, type: :model do
  describe "#low_stock?" do
    it "is true when quantity is at or below the threshold" do
      product = build(:product, quantity: 5)

      expect(product).to be_low_stock
    end

    it "is false when quantity is above the threshold" do
      product = build(:product, quantity: 6)

      expect(product).not_to be_low_stock
    end
  end

  describe "validations" do
    it "requires a supplier reference" do
      product = build(:product, supplied_by: nil)

      expect(product).not_to be_valid
      expect(product.errors[:supplied_by]).to be_present
    end
  end
end
