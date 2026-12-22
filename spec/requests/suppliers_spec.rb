require "rails_helper"

RSpec.describe "Suppliers", type: :request do
  let(:manager) { create(:user, :manager) }
  let(:company) { create(:company, :with_manager, manager: manager, name: "Gray Nicols") }

  before { sign_in manager }

  it "lists suppliers and keeps a single New Supplier action" do
    create(:supplier, company: company, name: "Acme Supply")

    get company_suppliers_path(company)

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Acme Supply")
    expect(response.body.scan("New Supplier").size).to eq(1)
  end

  it "shows an empty state without a duplicate New Supplier button" do
    get company_suppliers_path(company)

    expect(response.body).to include("No suppliers yet")
    expect(response.body.scan("New Supplier").size).to eq(1)
  end

  it "creates a supplier" do
    expect do
      post company_suppliers_path(company), params: {
        supplier: { name: "Acme Supply", email: "acme@example.com", cnic: "4210112345671" }
      }
    end.to change(Supplier, :count).by(1)

    expect(response).to redirect_to(company_suppliers_path(company))
  end

  it "updates a supplier" do
    supplier = create(:supplier, company: company, name: "Old Supplier")

    patch company_supplier_path(company, supplier), params: {
      supplier: { name: "New Supplier Name", email: supplier.email, cnic: supplier.cnic }
    }

    expect(response).to redirect_to(company_suppliers_path(company))
    expect(supplier.reload.name).to eq("New Supplier Name")
  end

  it "deletes a supplier" do
    supplier = create(:supplier, company: company)

    expect do
      delete company_supplier_path(company, supplier)
    end.to change(Supplier, :count).by(-1)

    expect(response).to redirect_to(company_suppliers_path(company))
  end
end
