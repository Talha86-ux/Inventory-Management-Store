class ProductsController < ApplicationController
  before_action :set_company
  before_action :set_product, only: [:edit, :update, :destroy]
  before_action :set_suppliers, only: [:new, :create, :edit, :update]

  def index
    @products = Product.all
  end

  def show
    @product = Product.find(params[:id])
  end

  def new
    @product = Product.new
  end

  def create
    @product = Product.new(product_params)

    if @product.save
      redirect_to company_products_path(@company), notice: "Product was successfully created."
    else
      render :new
    end
  end

  def edit
  end

  def update
    if @product.update(product_params)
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

  def set_product
    @product = Product.find(params[:id])
  end

  def set_suppliers
    @suppliers = @company.suppliers.order(:name)
  end

  def product_params
    params.require(:product).permit(:title, :description, :supplier_id, :quantity, :supplied_by)
  end
end
