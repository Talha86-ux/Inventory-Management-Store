require "rails_helper"

RSpec.describe LowStockCheckWorker, type: :worker do
  let!(:admin) { create(:user, :admin, name: "Alex Admin", email: "admin-alert@example.com") }
  let(:manager) { create(:user, :manager, name: "Alex Manager", email: "manager-alert@example.com") }
  let(:company) { create(:company, :with_manager, manager: manager, name: "Gray Nicols") }
  let(:supplier) { create(:supplier, company: company, name: "Acme Supply") }

  before { ActionMailer::Base.deliveries.clear }

  it "emails the company manager with that company's low stock items" do
    create(:product, supplier: supplier, title: "Bat", quantity: 3)
    create(:product, supplier: supplier, title: "Helmet", quantity: 12)

    expect do
      described_class.new.perform
    end.to change { ActionMailer::Base.deliveries.size }.by(1)

    mail = ActionMailer::Base.deliveries.last
    expect(mail.to).to eq(["manager-alert@example.com"])
    expect(mail.subject).to include("Gray Nicols")
    expect(mail.body.encoded).to include("Bat")
    expect(mail.body.encoded).to include("3")
    expect(mail.body.encoded).not_to include("Helmet")
    expect(ActionMailer::Base.deliveries.map(&:to).flatten).not_to include("admin-alert@example.com")
  end

  it "does not email a manager about another company's low stock" do
    other_manager = create(:user, :manager, email: "other-manager@example.com")
    other_company = create(:company, :with_manager, manager: other_manager, name: "Other Co")
    other_supplier = create(:supplier, company: other_company)
    create(:product, supplier: supplier, title: "Bat", quantity: 3)
    create(:product, supplier: other_supplier, title: "Pads", quantity: 1)

    described_class.new.perform

    manager_mail = ActionMailer::Base.deliveries.find { |delivery| delivery.to == ["manager-alert@example.com"] }
    other_mail = ActionMailer::Base.deliveries.find { |delivery| delivery.to == ["other-manager@example.com"] }

    expect(manager_mail.body.encoded).to include("Bat")
    expect(manager_mail.body.encoded).not_to include("Pads")
    expect(other_mail.body.encoded).to include("Pads")
    expect(other_mail.body.encoded).not_to include("Bat")
  end

  it "does not send email when no products are low on stock" do
    create(:product, supplier: supplier, title: "Helmet", quantity: 12)

    expect do
      described_class.new.perform
    end.not_to change { ActionMailer::Base.deliveries.size }
  end
end
