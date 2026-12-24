require "rails_helper"

RSpec.describe "Orders", type: :request do
  let(:manager) { create(:user, :manager) }
  let(:company) { create(:company, :with_manager, manager: manager) }
  let(:customer) { create(:customer, company: company, name: "Sara Buyer") }
  let(:supplier) { create(:supplier, company: company) }
  let(:product) { create(:product, supplier: supplier, title: "Bat") }

  before { sign_in manager }

  def order_params(overrides = {})
    {
      order: {
        customer_name: customer.name,
        customer_email: customer.email,
        customer_cnic: customer.cnic,
        invoice_date: Date.current,
        tax: 5,
        line_items_attributes: {
          "0" => { product: product.id, price: 50, currency: "USD", quantity: 2 }
        }
      }.merge(overrides)
    }
  end

  it "lists orders and keeps a single New Order action" do
    create(:order, :with_line_item, customer: customer, invoice_no: 111)

    get orders_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Sara Buyer")
    expect(response.body).to include(company_customer_path(company, customer))
    expect(response.body).not_to include("Invoice No")
    expect(response.body.scan("New Order").size).to eq(1)
  end

  it "shows an empty state without a duplicate New Order button" do
    get orders_path

    expect(response.body).to include("No orders yet")
    expect(response.body.scan("New Order").size).to eq(1)
  end

  it "asks for customer details on the new order form without an invoice number field" do
    product

    get new_order_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Customer")
    expect(response.body).to include("CNIC")
    expect(response.body).to include("required-mark")
    expect(response.body).to include("Currency")
    expect(response.body).to include("Euro")
    expect(response.body).to include("Dollar")
    expect(response.body).to include("Pound")
    expect(response.body).to include("PKR")
    expect(response.body).not_to include("invoice_no")
    expect(response.body).not_to include("Select a customer")
  end

  it "asks for a currency beside price on the edit order form" do
    order = create(:order, :with_line_item, customer: customer, invoice_no: 111)

    get edit_order_path(order)

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Currency")
    expect(response.body).to include("Euro")
    expect(response.body).to include("Dollar")
    expect(response.body).to include("Pound")
    expect(response.body).to include("PKR")
  end

  it "creates an order with a generated invoice number and attaches the customer" do
    expect do
      post orders_path, params: order_params
    end.to change(Order, :count).by(1)

    order = Order.last
    expect(response).to redirect_to(order_path(order))
    expect(order.customer_id).to eq(customer.id)
    expect(order.invoice_no).to be_present
    expect(order.line_items.count).to eq(1)
    expect(order.line_items.first.product.to_s).to eq(product.id.to_s)
    expect(order.line_items.first.currency).to eq("USD")
    expect(product.reload.quantity).to eq(8)
  end

  it "does not create an order when the requested quantity exceeds stock" do
    gloves = create(:product, supplier: supplier, title: "Gloves", quantity: 2)

    expect do
      post orders_path, params: order_params.deep_merge(
        order: { line_items_attributes: { "0" => { product: gloves.id, quantity: 10 } } }
      )
    end.not_to change(Order, :count)

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Gloves only has 2 in stock")
    expect(gloves.reload.quantity).to eq(2)
  end

  it "creates a customer from the order form when the CNIC is new" do
    product

    expect do
      post orders_path, params: {
        order: {
          customer_name: "New Buyer",
          customer_email: "new.buyer@example.com",
          customer_cnic: "3520299988877",
          invoice_date: Date.current,
          tax: 5,
          line_items_attributes: {
            "0" => { product: product.id, price: 50, currency: "USD", quantity: 2 }
          }
        }
      }
    end.to change(Customer, :count).by(1).and change(Order, :count).by(1)

    order = Order.last
    expect(order.customer.name).to eq("New Buyer")
    expect(order.customer.email).to eq("new.buyer@example.com")
    expect(order.customer.cnic).to eq("3520299988877")
    expect(order.customer.company_id).to eq(company.id)
    expect(order.invoice_no).to be_present
    expect(order.line_items.first.currency).to eq("USD")
  end

  it "reuses an existing customer when the CNIC matches" do
    expect do
      post orders_path, params: order_params(customer_name: "Sara Buyer Updated")
    end.to change(Order, :count).by(1)

    expect(Customer.where(company: company, cnic: customer.cnic).count).to eq(1)
    expect(Order.last.customer_id).to eq(customer.id)
    expect(customer.reload.name).to eq("Sara Buyer Updated")
  end

  it "shows order details without the invoice number" do
    order = create(:order, :with_line_item, customer: customer, invoice_no: 111)

    get order_path(order)

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Order ##{order.id}")
    expect(response.body).to include("Sara Buyer")
    expect(response.body).to include("Invoice PDF")
    expect(response.body).not_to include("Invoice No")
    expect(response.body).to include(Product.find(order.line_items.first.product).title)
    expect(response.body).to include("PKR")
  end

  it "renders the invoice PDF with the generated invoice number" do
    order = create(:order, :with_line_item, customer: customer, invoice_no: 321)

    get invoice_order_path(order)

    expect(response).to have_http_status(:ok)
    expect(response.media_type).to eq("application/pdf")
    expect(response.body).to include("%PDF")

    pdf_text = response.body.scan(/<([0-9A-Fa-f]+)>/).flatten.map { |hex| [hex].pack("H*") }.join
    expect(pdf_text).to include("Invoice No: 321")
    expect(pdf_text).to include("PKR")
  end

  it "updates an order without changing the invoice number" do
    order = create(:order, :with_line_item, customer: customer, invoice_no: 111)
    line_item = order.line_items.first

    patch order_path(order), params: order_params(
      tax: 8,
      invoice_no: 222,
      line_items_attributes: {
        "0" => { id: line_item.id, product: line_item.product, price: 50, currency: "USD", quantity: 2 }
      }
    )

    expect(response).to redirect_to(order_path(order))
    expect(order.reload.invoice_no).to eq(111)
    expect(order.tax.to_d).to eq(8)
    expect(order.customer_id).to eq(customer.id)
    expect(order.line_items.first.currency).to eq("USD")
  end

  it "does not update an order when quantity exceeds remaining stock" do
    order = create(:order, :with_line_item, customer: customer, invoice_no: 111)
    line_item = order.line_items.first
    ordered_product = Product.find(line_item.product)
    ordered_product.update!(quantity: 0)

    patch order_path(order), params: order_params(
      line_items_attributes: {
        "0" => { id: line_item.id, product: line_item.product, price: 50, currency: "PKR", quantity: 10 }
      }
    )

    expect(response).to have_http_status(:ok)
    expect(line_item.reload.quantity).to eq(2)
    expect(ordered_product.reload.quantity).to eq(0)
    expect(response.body).to include("#{ordered_product.title} only has 2 in stock")
  end

  it "does not create an order with an unsupported currency" do
    expect do
      post orders_path, params: order_params.deep_merge(
        order: { line_items_attributes: { "0" => { currency: "JPY" } } }
      )
    end.not_to change(Order, :count)

    expect(response).to have_http_status(:ok)
  end

  it "deletes an order" do
    order = create(:order, :with_line_item, customer: customer)

    reserved_product = Product.find(order.line_items.first.product)
    reserved_quantity = order.line_items.first.quantity
    stock_before_delete = reserved_product.quantity

    expect do
      delete order_path(order)
    end.to change(Order, :count).by(-1)

    expect(response).to redirect_to(orders_path)
    expect(reserved_product.reload.quantity).to eq(stock_before_delete + reserved_quantity)
  end
end
