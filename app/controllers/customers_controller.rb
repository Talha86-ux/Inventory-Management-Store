class CustomersController < ApplicationController
  before_action :set_company
  before_action :set_customer, only: %i[show edit update destroy]

  def index
    @customers = @company.customers
  end

  def show
  end

  def new
    @customer = @company.customers.new
  end

  def edit
  end

  def create
    @customer = @company.customers.new(customer_params)

    respond_to do |format|
      if @customer.save
        format.html { redirect_to company_customers_path(@company), notice: "Customer was successfully created." }
        format.json { render :show, status: :created, location: @customer }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @customer.errors, status: :unprocessable_entity }
      end
    end
  end

  def update
    respond_to do |format|
      if @customer.update(customer_params)
        format.html { redirect_to company_customers_path(@company), notice: "Customer was successfully updated." }
        format.json { render :show, status: :ok, location: @customer }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @customer.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @customer.destroy
    respond_to do |format|
      format.html { redirect_to company_customers_path(@company), notice: "Customer was successfully deleted." }
      format.json { head :no_content }
    end
  end

  private

  def set_company
    @company = Company.find(params[:company_id])
  end

  def set_customer
    @customer = @company.customers.find(params[:id])
  end

  def customer_params
    params.require(:customer).permit(:name, :email, :cnic)
  end
end
