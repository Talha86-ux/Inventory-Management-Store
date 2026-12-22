require "rails_helper"

RSpec.describe "Admin users", type: :request do
  let(:admin) { create(:user, :admin) }

  before { sign_in admin }

  describe "GET /" do
    it "lists employees" do
      manager = create(:user, :manager, name: "Pat Manager")

      get root_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Pat Manager")
      expect(response.body).to include(manager.email)
    end
  end

  describe "POST /users/new" do
    it "creates a manager" do
      expect do
        post users_new_path, params: {
          user: {
            name: "New Manager",
            email: "new-manager@example.com",
            role: "Manager",
            password: "password123",
            password_confirmation: "password123"
          }
        }
      end.to change(User, :count).by(1)

      expect(response).to redirect_to(root_path)
      expect(User.find_by(email: "new-manager@example.com").role).to eq("Manager")
    end
  end

  describe "PATCH /edit_users/edit" do
    it "updates a user" do
      manager = create(:user, :manager, name: "Old Name")

      patch edit_users_edit_path, params: {
        id: manager.id,
        user: { name: "Updated Name", email: manager.email, role: "Manager" }
      }

      expect(response).to redirect_to(root_path)
      expect(manager.reload.name).to eq("Updated Name")
    end
  end

  describe "DELETE /users/delete" do
    it "deletes a user" do
      manager = create(:user, :manager)

      expect do
        delete users_delete_path(id: manager.id)
      end.to change(User, :count).by(-1)

      expect(response).to redirect_to(root_path)
    end
  end
end
