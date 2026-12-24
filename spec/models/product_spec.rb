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

  describe ".low_stock" do
    it "returns products at or below the threshold" do
      low = create(:product, quantity: 5)
      create(:product, quantity: 6)

      expect(Product.low_stock).to contain_exactly(low)
    end
  end

  describe "validations" do
    it "requires a supplier" do
      product = build(:product, supplier: nil)

      expect(product).not_to be_valid
      expect(product.errors[:supplier]).to be_present
    end
  end
end
