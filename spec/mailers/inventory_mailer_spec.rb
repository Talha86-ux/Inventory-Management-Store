require "rails_helper"

RSpec.describe InventoryMailer, type: :mailer do
  describe "#low_stock_alert" do
    it "lists each low stock product and its quantity" do
      admin = build(:user, :admin, name: "Alex Admin", email: "admin-alert@example.com")
      supplier = create(:supplier, name: "Acme Supply")
      product = create(:product, supplier: supplier, title: "Bat", quantity: 2)

      mail = described_class.low_stock_alert(admin, [product])

      expect(mail.to).to eq(["admin-alert@example.com"])
      expect(mail.subject).to include("Low stock alert")
      expect(mail.body.encoded).to include("Bat")
      expect(mail.body.encoded).to include("2")
      expect(mail.body.encoded).to include("Acme Supply")
    end
  end
end
