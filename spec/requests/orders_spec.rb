require "rails_helper"

RSpec.describe "Orders", type: :request do
  let(:manager) { create(:user, :manager) }
  let(:company) { create(:company, :with_manager, manager: manager) }
  let(:customer) { create(:customer, company: company, name: "Sara Buyer") }
  let(:supplier) { create(:supplier, company: company) }
  let(:product) { create(:product, supplier: supplier, title: "Bat", supplied_by: supplier.id) }

  before { sign_in manager }

  def order_params(overrides = {})
    {
      order: {
        customer_list: customer.id,
        invoice_no: 2001,
        invoice_date: Date.current,
        tax: 5,
        line_items_attributes: {
          "0" => { product: product.id, price: 50, quantity: 2 }
        }
      }.merge(overrides)
    }
  end

  it "lists orders and keeps a single New Order action" do
    order = create(:order, :with_line_item, customer_list: customer.id, invoice_no: 111)

    get orders_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Sara Buyer")
    expect(response.body).to include(order.invoice_no.to_s)
    expect(response.body.scan("New Order").size).to eq(1)
  end

  it "shows an empty state without a duplicate New Order button" do
    get orders_path

    expect(response.body).to include("No orders yet")
    expect(response.body.scan("New Order").size).to eq(1)
  end

  it "creates an order with line items" do
    expect do
      post orders_path, params: order_params
    end.to change(Order, :count).by(1)

    order = Order.last
    expect(response).to redirect_to(order_path(order))
    expect(order.line_items.count).to eq(1)
    expect(order.line_items.first.product.to_s).to eq(product.id.to_s)
  end

  it "shows order details" do
    order = create(:order, :with_line_item, customer_list: customer.id)

    get order_path(order)

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Order ##{order.id}")
    expect(response.body).to include("Sara Buyer")
    expect(response.body).to include(Product.find(order.line_items.first.product).title)
  end

  it "updates an order" do
    order = create(:order, :with_line_item, customer_list: customer.id, invoice_no: 111)

    patch order_path(order), params: order_params(invoice_no: 222)

    expect(response).to redirect_to(order_path(order))
    expect(order.reload.invoice_no).to eq(222)
  end

  it "deletes an order" do
    order = create(:order, :with_line_item, customer_list: customer.id)

    expect do
      delete order_path(order)
    end.to change(Order, :count).by(-1)

    expect(response).to redirect_to(orders_path)
  end
end
