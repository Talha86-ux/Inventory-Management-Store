require "rails_helper"

RSpec.describe "Products", type: :request do
  let(:manager) { create(:user, :manager) }
  let(:company) { create(:company, :with_manager, manager: manager) }
  let(:supplier) { create(:supplier, company: company, name: "Acme Supply") }

  before { sign_in manager }

  def product_params(overrides = {})
    {
      product: {
        title: "Ball",
        description: "Leather ball",
        quantity: 12,
        supplier_name: supplier.name,
        supplier_email: supplier.email,
        supplier_cnic: supplier.cnic
      }.merge(overrides)
    }
  end

  it "lists products with supplier names and low-stock highlighting" do
    create(:product, supplier: supplier, title: "Bat", quantity: 3)

    get company_products_path(company)

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Bat")
    expect(response.body).to include("Acme Supply")
    expect(response.body).to include(company_supplier_path(company, supplier))
    expect(response.body).to include("is-low")
    expect(response.body.scan("New Product").size).to eq(1)
  end

  it "shows an empty state without a duplicate New Product button" do
    get company_products_path(company)

    expect(response.body).to include("No products yet")
    expect(response.body.scan("New Product").size).to eq(1)
  end

  it "asks for supplier details on the new product form" do
    get new_company_product_path(company)

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Supplier")
    expect(response.body).to include("CNIC")
    expect(response.body).to include("required-mark")
    expect(response.body).not_to include("Select a supplier")
  end

  it "creates a product and attaches the supplier" do
    expect do
      post company_products_path(company), params: product_params
    end.to change(Product, :count).by(1)

    expect(response).to redirect_to(company_products_path(company))
    expect(Product.last.supplier_id).to eq(supplier.id)
  end

  it "creates a supplier from the product form when the CNIC is new" do
    expect do
      post company_products_path(company), params: {
        product: {
          title: "Ball",
          description: "Leather ball",
          quantity: 12,
          supplier_name: "New Vendor",
          supplier_email: "vendor@example.com",
          supplier_cnic: "4210199988877"
        }
      }
    end.to change(Supplier, :count).by(1).and change(Product, :count).by(1)

    product = Product.last
    expect(product.supplier.name).to eq("New Vendor")
    expect(product.supplier.email).to eq("vendor@example.com")
    expect(product.supplier.cnic).to eq("4210199988877")
    expect(product.supplier.company_id).to eq(company.id)
  end

  it "reuses an existing supplier when the CNIC matches" do
    expect do
      post company_products_path(company), params: product_params(supplier_name: "Acme Supply Updated")
    end.to change(Product, :count).by(1)

    expect(Supplier.where(company: company, cnic: supplier.cnic).count).to eq(1)
    expect(Product.last.supplier_id).to eq(supplier.id)
    expect(supplier.reload.name).to eq("Acme Supply Updated")
  end

  it "updates a product" do
    product = create(:product, supplier: supplier, title: "Old Title")

    patch company_product_path(company, product), params: {
      product: {
        title: "New Title",
        description: product.description,
        quantity: 8,
        supplier_name: supplier.name,
        supplier_email: supplier.email,
        supplier_cnic: supplier.cnic
      }
    }

    expect(response).to redirect_to(company_products_path(company))
    expect(product.reload.title).to eq("New Title")
    expect(product.supplier_id).to eq(supplier.id)
  end

  it "deletes a product" do
    product = create(:product, supplier: supplier)

    expect do
      delete company_product_path(company, product)
    end.to change(Product, :count).by(-1)

    expect(response).to redirect_to(company_products_path(company))
  end
end
