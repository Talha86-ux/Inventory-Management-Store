class OrdersController < ApplicationController
  include PartyAssignment

  skip_before_action :verify_authenticity_token, only: [:create, :inquire_enterprise]

  before_action :set_order, only: [:show, :edit, :update, :destroy, :invoice]
  before_action :prepare_order_form, only: [:new, :create, :edit, :update]

  def index
    @orders = Order.includes(:customer).order(created_at: :desc)
  end

  def show
  end

  def invoice
    send_data OrderInvoicePdf.new(@order).render,
              filename: "invoice-#{@order.invoice_no}.pdf",
              type: "application/pdf",
              disposition: "inline"
  end

  def new
    @order = Order.new(invoice_date: Date.current)
    @order.line_items.build
  end

  def create
    @order = Order.new(order_params)
    assign_order_customer

    if @order.errors.empty? && @order.save
      redirect_to order_path(@order), notice: "Order was successfully created."
    else
      @order.line_items.build if @order.line_items.empty?
      render :new
    end
  end

  def edit
    @order.load_customer_details
    @order.line_items.build if @order.line_items.empty?
  end

  def update
    @order.assign_attributes(order_params)
    assign_order_customer

    if @order.errors.empty? && @order.save
      redirect_to order_path(@order), notice: "Order was successfully updated."
    else
      @order.line_items.build if @order.line_items.empty?
      render :edit
    end
  end

  def destroy
    @order.destroy
    redirect_to orders_path, notice: "Order was successfully deleted."
  end

  private

  def set_order
    @order = Order.find(params[:id])
  end

  def prepare_order_form
    @products = Product.order(:title)
  end

  def assign_order_customer
    assign_registered_party(
      @order,
      company: current_company,
      party_class: Customer,
      name: @order.customer_name,
      email: @order.customer_email,
      cnic: @order.customer_cnic,
      error_prefix: "customer"
    ) { |customer| @order.customer = customer }
  end

  def order_params
    params.require(:order).permit(
      :invoice_date,
      :tax,
      :customer_name,
      :customer_email,
      :customer_cnic,
      line_items_attributes: [:price, :currency, :quantity, :total_price, :order_id, :product_id, :product, :id, :_destroy]
    )
  end
end
