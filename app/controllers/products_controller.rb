class ProductsController < ApplicationController
  include PartyAssignment

  before_action :set_company
  before_action :require_company_manager, only: [:low_stock]
  before_action :set_product, only: [:edit, :update, :destroy]

  def index
    @products = Product.includes(:supplier).all
  end

  def low_stock
    @products = @company.low_stock_products.includes(:supplier)
  end

  def show
    @product = Product.find(params[:id])
  end

  def new
    @product = Product.new
  end

  def create
    @product = Product.new(product_params)
    assign_product_supplier

    if @product.errors.empty? && @product.save
      redirect_to company_products_path(@company), notice: "Product was successfully created."
    else
      render :new
    end
  end

  def edit
    @product.load_supplier_details
  end

  def update
    @product.assign_attributes(product_params)
    assign_product_supplier

    if @product.errors.empty? && @product.save
      redirect_to company_products_path(@company), notice: "Product was successfully updated."
    else
      render :edit
    end
  end

  def destroy
    @product.destroy
    redirect_to company_products_path(@company), notice: "Product was successfully deleted."
  end

  private

  def set_company
    @company = Company.find(params[:company_id])
  end

  def require_company_manager
    return if current_user.role == "Manager" && current_company == @company

    redirect_to root_path, alert: "Only company managers can view low stock alerts."
  end

  def set_product
    @product = Product.find(params[:id])
  end

  def assign_product_supplier
    assign_registered_party(
      @product,
      company: @company,
      party_class: Supplier,
      name: @product.supplier_name,
      email: @product.supplier_email,
      cnic: @product.supplier_cnic,
      error_prefix: "supplier"
    ) { |supplier| @product.supplier = supplier }
  end

  def product_params
    params.require(:product).permit(
      :title,
      :description,
      :quantity,
      :supplier_name,
      :supplier_email,
      :supplier_cnic
    )
  end
end
