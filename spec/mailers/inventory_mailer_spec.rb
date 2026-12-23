require "rails_helper"

RSpec.describe InventoryMailer, type: :mailer do
  describe "#low_stock_alert" do
    it "lists each low stock product and its quantity for the company manager" do
      manager = build(:user, :manager, name: "Alex Manager", email: "manager-alert@example.com")
      company = build(:company, name: "Gray Nicols")
      supplier = create(:supplier, name: "Acme Supply")
      product = create(:product, supplier: supplier, title: "Bat", quantity: 2)

      mail = described_class.low_stock_alert(manager, company, [product])

      expect(mail.to).to eq(["manager-alert@example.com"])
      expect(mail.subject).to include("Gray Nicols")
      expect(mail.body.encoded).to include("Bat")
      expect(mail.body.encoded).to include("2")
      expect(mail.body.encoded).to include("Acme Supply")
    end
  end
end
