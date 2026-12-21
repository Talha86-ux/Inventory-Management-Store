class CompaniesController < ApplicationController
  before_action :set_company, only: [:show, :edit, :update, :destroy]

  def index
    if current_user.role == "Admin"
      @companies = Company.all
    else
      @companies = Company.where(assign_manager: [current_user.id, current_user.id.to_s])
    end
  end

  def show
  end

  def new
    @company = Company.new
    @managers = User.where(role: "Manager").order(:name)
  end

  def create
    @company = Company.new(company_params)
    @company.user_id = current_user.id
    if @company.save
      redirect_to companies_path, notice: "Company was successfully created."
    else
      @managers = User.where(role: "Manager").order(:name)
      render :new
    end
  end

  def edit
    @managers = User.where(role: "Manager").order(:name)
  end

  def update
    if @company.update(company_params)
      redirect_to companies_path, notice: "Company was successfully updated."
    else
      @managers = User.where(role: "Manager").order(:name)
      render :edit
    end
  end

  def destroy
    @company.destroy
    redirect_to companies_path, notice: "Company was successfully deleted."
  end

  private

  def set_company
    @company = Company.find(params[:id])
  end

  def company_params
    params.require(:company).permit(:name, :business_domain, :user_id, :assign_manager)
  end
end
