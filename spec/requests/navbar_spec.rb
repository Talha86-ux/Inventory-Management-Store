require "rails_helper"

RSpec.describe "Navbar", type: :request do
  describe "admin navigation" do
    it "shows admin links and the profile menu without a New Company navbar item" do
      admin = create(:user, :admin, name: "Alex Admin")
      sign_in admin

      get root_path

      expect(response.body).to include("Employees")
      expect(response.body).to include("Add Manager")
      expect(response.body).to include("Companies")
      expect(response.body).not_to include("Low Stock")
      expect(response.body).not_to include(">New Company<")
      expect(response.body).to include("profile-menu")
      expect(response.body).to include("Edit Profile")
      expect(response.body).to include("Sign out")
      expect(response.body).to include("Alex Admin")
    end
  end

  describe "manager navigation" do
    it "shows inventory links when a company is assigned" do
      manager = create(:user, :manager, name: "Alex Manager")
      company = create(:company, :with_manager, manager: manager, name: "Gray Nicols")
      sign_in manager

      get root_path

      expect(response.body).not_to include(">Customers<")
      expect(response.body).not_to include(">Suppliers<")
      expect(response.body).to include("Products")
      expect(response.body).to include("Low Stock")
      expect(response.body).to include("Orders")
      expect(response.body).to include("Company Details")
      expect(response.body).to include(company_products_path(company))
      expect(response.body).to include(low_stock_company_products_path(company))
      expect(response.body).to include("profile-menu")
    end

    it "hides inventory links when no company is assigned" do
      manager = create(:user, :manager)
      sign_in manager

      get root_path

      expect(response.body).to include("No company is assigned")
      expect(response.body).not_to include(">Customers<")
      expect(response.body).to include("Company Details")
    end
  end
end
