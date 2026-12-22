require "rails_helper"

RSpec.describe "Companies", type: :request do
  describe "admin flow" do
    let(:admin) { create(:user, :admin) }
    let(:manager) { create(:user, :manager, name: "Assigned Manager") }

    before { sign_in admin }

    it "lists companies and keeps New Company on the page, not the navbar" do
      company = create(:company, name: "Gray Nicols", user: admin)

      get companies_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Gray Nicols")
      expect(response.body.scan("New Company").size).to eq(1)
      expect(response.body).to include(new_company_path)
    end

    it "creates a company assigned to a manager" do
      expect do
        post companies_path, params: {
          company: {
            name: "Gray Nicols",
            business_domain: "Sports",
            assign_manager: manager.id
          }
        }
      end.to change(Company, :count).by(1)

      expect(response).to redirect_to(companies_path)
      expect(Company.last.assign_manager.to_s).to eq(manager.id.to_s)
    end

    it "updates a company" do
      company = create(:company, user: admin, name: "Old Co")

      patch company_path(company), params: {
        company: {
          name: "New Co",
          business_domain: "Food",
          assign_manager: manager.id
        }
      }

      expect(response).to redirect_to(companies_path)
      expect(company.reload.name).to eq("New Co")
    end

    it "deletes a company" do
      company = create(:company, user: admin)

      expect do
        delete company_path(company)
      end.to change(Company, :count).by(-1)

      expect(response).to redirect_to(companies_path)
    end
  end

  describe "manager flow" do
    it "shows only the assigned company" do
      manager = create(:user, :manager)
      assigned = create(:company, :with_manager, manager: manager, name: "Assigned Co")
      create(:company, name: "Other Co")
      sign_in manager

      get companies_path

      expect(response.body).to include("Assigned Co")
      expect(response.body).not_to include("Other Co")
      expect(response.body).to include(company_path(assigned))
    end
  end
end
