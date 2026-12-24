require "rails_helper"

RSpec.describe "Customers", type: :request do
  let(:manager) { create(:user, :manager) }
  let(:company) { create(:company, :with_manager, manager: manager) }

  before { sign_in manager }

  it "does not expose a standalone customers list" do
    expect do
      get "/companies/#{company.id}/customers"
    end.to raise_error(ActionController::RoutingError)
  end

  it "shows a customer reached from orders" do
    customer = create(:customer, company: company, name: "Sara Buyer")

    get company_customer_path(company, customer)

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Sara Buyer")
    expect(response.body).to include(orders_path)
  end

  it "updates a customer" do
    customer = create(:customer, company: company, name: "Old Name")

    patch company_customer_path(company, customer), params: {
      customer: { name: "New Name", email: customer.email, cnic: customer.cnic }
    }

    expect(response).to redirect_to(company_customer_path(company, customer))
    expect(customer.reload.name).to eq("New Name")
  end

  it "deletes a customer" do
    customer = create(:customer, company: company)

    expect do
      delete company_customer_path(company, customer)
    end.to change(Customer, :count).by(-1)

    expect(response).to redirect_to(orders_path)
  end
end
