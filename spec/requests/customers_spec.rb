require "rails_helper"

RSpec.describe "Customers", type: :request do
  let(:manager) { create(:user, :manager) }
  let(:company) { create(:company, :with_manager, manager: manager) }

  before { sign_in manager }

  it "lists customers and keeps a single New Customer action" do
    create(:customer, company: company, name: "Sara Buyer")

    get company_customers_path(company)

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Sara Buyer")
    expect(response.body.scan("New Customer").size).to eq(1)
  end

  it "shows an empty state without a duplicate New Customer button" do
    get company_customers_path(company)

    expect(response.body).to include("No customers yet")
    expect(response.body.scan("New Customer").size).to eq(1)
  end

  it "creates a customer" do
    expect do
      post company_customers_path(company), params: {
        customer: { name: "Sara Buyer", email: "sara@example.com", cnic: "3520212345671" }
      }
    end.to change(Customer, :count).by(1)

    expect(response).to redirect_to(company_customers_path(company))
  end

  it "updates a customer" do
    customer = create(:customer, company: company, name: "Old Name")

    patch company_customer_path(company, customer), params: {
      customer: { name: "New Name", email: customer.email, cnic: customer.cnic }
    }

    expect(response).to redirect_to(company_customers_path(company))
    expect(customer.reload.name).to eq("New Name")
  end

  it "deletes a customer" do
    customer = create(:customer, company: company)

    expect do
      delete company_customer_path(company, customer)
    end.to change(Customer, :count).by(-1)

    expect(response).to redirect_to(company_customers_path(company))
  end
end
