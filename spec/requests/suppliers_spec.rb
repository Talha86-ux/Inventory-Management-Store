require "rails_helper"

RSpec.describe "Suppliers", type: :request do
  let(:manager) { create(:user, :manager) }
  let(:company) { create(:company, :with_manager, manager: manager, name: "Gray Nicols") }

  before { sign_in manager }

  it "does not expose a standalone suppliers list" do
    expect do
      get "/companies/#{company.id}/suppliers"
    end.to raise_error(ActionController::RoutingError)
  end

  it "shows a supplier reached from products" do
    supplier = create(:supplier, company: company, name: "Acme Supply")

    get company_supplier_path(company, supplier)

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Acme Supply")
    expect(response.body).to include(company_products_path(company))
  end

  it "updates a supplier" do
    supplier = create(:supplier, company: company, name: "Old Supplier")

    patch company_supplier_path(company, supplier), params: {
      supplier: { name: "New Supplier Name", email: supplier.email, cnic: supplier.cnic }
    }

    expect(response).to redirect_to(company_supplier_path(company, supplier))
    expect(supplier.reload.name).to eq("New Supplier Name")
  end

  it "deletes a supplier" do
    supplier = create(:supplier, company: company)

    expect do
      delete company_supplier_path(company, supplier)
    end.to change(Supplier, :count).by(-1)

    expect(response).to redirect_to(company_products_path(company))
  end
end
