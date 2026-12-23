require "rails_helper"

RSpec.describe LowStockCheckWorker, type: :worker do
  let!(:admin) { create(:user, :admin, name: "Alex Admin", email: "admin-alert@example.com") }
  let(:supplier) { create(:supplier, name: "Acme Supply") }

  before { ActionMailer::Base.deliveries.clear }

  it "emails admins with low stock items and their quantities" do
    create(:product, supplier: supplier, title: "Bat", quantity: 3)
    create(:product, supplier: supplier, title: "Helmet", quantity: 12)

    expect do
      described_class.new.perform
    end.to change { ActionMailer::Base.deliveries.size }.by(User.where(role: "Admin").count)

    mail = ActionMailer::Base.deliveries.find { |delivery| delivery.to == ["admin-alert@example.com"] }
    expect(mail).to be_present
    expect(mail.subject).to include("Low stock alert")
    expect(mail.body.encoded).to include("Bat")
    expect(mail.body.encoded).to include("3")
    expect(mail.body.encoded).not_to include("Helmet")
  end

  it "does not send email when no products are low on stock" do
    create(:product, supplier: supplier, title: "Helmet", quantity: 12)

    expect do
      described_class.new.perform
    end.not_to change { ActionMailer::Base.deliveries.size }
  end
end
