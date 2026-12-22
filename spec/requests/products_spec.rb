require "rails_helper"

RSpec.describe "Products", type: :request do
  let(:manager) { create(:user, :manager) }
  let(:company) { create(:company, :with_manager, manager: manager) }
  let(:supplier) { create(:supplier, company: company, name: "Acme Supply") }

  before { sign_in manager }

  it "lists products with supplier names and low-stock highlighting" do
    create(:product, supplier: supplier, title: "Bat", quantity: 3, supplied_by: supplier.id)

    get company_products_path(company)

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Bat")
    expect(response.body).to include("Acme Supply")
    expect(response.body).to include("is-low")
    expect(response.body.scan("New Product").size).to eq(1)
  end

  it "shows an empty state without a duplicate New Product button" do
    get company_products_path(company)

    expect(response.body).to include("No products yet")
    expect(response.body.scan("New Product").size).to eq(1)
  end

  it "creates a product" do
    expect do
      post company_products_path(company), params: {
        product: {
          title: "Ball",
          description: "Leather ball",
          supplied_by: supplier.id,
          quantity: 12
        }
      }
    end.to change(Product, :count).by(1)

    expect(response).to redirect_to(company_products_path(company))
  end

  it "updates a product" do
    product = create(:product, supplier: supplier, title: "Old Title", supplied_by: supplier.id)

    patch company_product_path(company, product), params: {
      product: {
        title: "New Title",
        description: product.description,
        supplied_by: supplier.id,
        quantity: 8
      }
    }

    expect(response).to redirect_to(company_products_path(company))
    expect(product.reload.title).to eq("New Title")
  end

  it "deletes a product" do
    product = create(:product, supplier: supplier, supplied_by: supplier.id)

    expect do
      delete company_product_path(company, product)
    end.to change(Product, :count).by(-1)

    expect(response).to redirect_to(company_products_path(company))
  end
end
