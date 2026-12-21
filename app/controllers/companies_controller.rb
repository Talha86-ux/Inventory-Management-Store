class CompaniesController < ApplicationController
  def index
    if current_user.role == "Admin"
      @companies = Company.all
    else
      @companies = Company.where(assign_manager: [current_user.id, current_user.id.to_s])
    end
  end

  def show
    @company = Company.find(params[:id])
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
    @company = Company.find(params[:id])
    @managers = User.where(role: "Manager").order(:name)
  end

  def update
    @company = Company.find(params[:id])
    if @company.update(company_params)
      redirect_to companies_path, notice: "Company was successfully updated."
    else
      @managers = User.where(role: "Manager").order(:name)
      render :edit
    end
  end

  def destroy
    @company = Company.find(params[:id])
    @company.destroy
    redirect_to companies_path, notice: "Company was successfully deleted."
  end

  private

  def company_params
    params.require(:company).permit(:name, :business_domain, :user_id, :assign_manager)
  end
end
