class SuppliersController < ApplicationController
  before_action :set_company
  before_action :set_supplier, only: %i[show edit update destroy]

  def show
  end

  def edit
  end

  def update
    respond_to do |format|
      if @supplier.update(supplier_params)
        format.html { redirect_to company_supplier_path(@company, @supplier), notice: "Supplier was successfully updated." }
        format.json { render :show, status: :ok, location: @supplier }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @supplier.errors, status: :unprocessable_entity }
      end
    end
  end

  def destroy
    @supplier.destroy
    respond_to do |format|
      format.html { redirect_to company_products_path(@company), notice: "Supplier was successfully deleted." }
      format.json { head :no_content }
    end
  end

  private

  def set_company
    @company = Company.find(params[:company_id])
  end

  def set_supplier
    @supplier = @company.suppliers.find(params[:id])
  end

  def supplier_params
    params.require(:supplier).permit(:name, :email, :cnic)
  end
end
