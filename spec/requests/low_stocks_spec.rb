require "rails_helper"

RSpec.describe "Low stocks", type: :request do
  let(:manager) { create(:user, :manager) }
  let(:company) { create(:company, :with_manager, manager: manager, name: "Gray Nicols") }
  let(:supplier) { create(:supplier, company: company, name: "Acme Supply") }

  it "shows the manager only their company's low stock items" do
    other_company = create(:company, :with_manager)
    other_supplier = create(:supplier, company: other_company)
    create(:product, supplier: supplier, title: "Bat", quantity: 4)
    create(:product, supplier: supplier, title: "Helmet", quantity: 15)
    create(:product, supplier: other_supplier, title: "Pads", quantity: 1)
    sign_in manager

    get low_stock_company_products_path(company)

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Bat")
    expect(response.body).to include("4")
    expect(response.body).not_to include("Helmet")
    expect(response.body).not_to include("Pads")
  end

  it "keeps admins away from the manager low stock page" do
    admin = create(:user, :admin)
    sign_in admin

    get low_stock_company_products_path(company)

    expect(response).to redirect_to(root_path)
  end

  it "keeps a manager away from another company's low stock page" do
    other_company = create(:company, :with_manager)
    sign_in manager

    get low_stock_company_products_path(other_company)

    expect(response).to redirect_to(root_path)
  end
end
