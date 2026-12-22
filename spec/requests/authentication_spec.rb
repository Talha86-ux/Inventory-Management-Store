require "rails_helper"

RSpec.describe "Authentication", type: :request do
  describe "protected pages" do
    it "redirects guests to the sign in page" do
      get root_path

      expect(response).to redirect_to(new_user_session_path)
    end
  end

  describe "sign in" do
    it "signs in with valid credentials" do
      user = create(:user, :admin)

      post user_session_path, params: { user: { email: user.email, password: "password123" } }

      expect(response).to redirect_to(root_path)
      follow_redirect!
      expect(response.body).to include("Welcome, #{user.name}")
    end

    it "rejects invalid credentials" do
      user = create(:user, :admin)

      post user_session_path, params: { user: { email: user.email, password: "wrong-password" } }

      expect(response).to have_http_status(:ok).or have_http_status(:unauthorized)
      expect(response.body).to include("Sign in").or include("Invalid")
    end
  end

  describe "sign up" do
    it "creates an admin account" do
      expect do
        post user_registration_path, params: {
          user: {
            name: "New Admin",
            email: "new-admin@example.com",
            role: "Admin",
            password: "password123",
            password_confirmation: "password123"
          }
        }
      end.to change(User, :count).by(1)

      expect(response).to redirect_to(root_path)
    end
  end

  describe "sign out" do
    it "signs the user out" do
      user = create(:user, :admin)
      sign_in user

      delete destroy_user_session_path

      expect(response).to redirect_to(root_path)
      get root_path
      expect(response).to redirect_to(new_user_session_path)
    end
  end
end
