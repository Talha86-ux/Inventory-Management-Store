require "rails_helper"

RSpec.describe "Profile", type: :request do
  let(:manager) { create(:user, :manager, name: "Alex Manager", email: "alex@example.com") }

  before { sign_in manager }

  it "renders the edit profile form with avatar upload" do
    get edit_user_registration_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Profile picture")
    expect(response.body).to include("Update Profile")
  end

  it "updates name and attaches an avatar" do
    avatar = fixture_file_upload(Rails.root.join("spec/fixtures/files/avatar.png"), "image/png")

    put user_registration_path, params: {
      user: {
        name: "Alex Updated",
        email: manager.email,
        current_password: "password123",
        avatar: avatar
      }
    }

    expect(response).to redirect_to(root_path)
    manager.reload
    expect(manager.name).to eq("Alex Updated")
    expect(manager.avatar).to be_attached
  end

  it "removes an attached avatar" do
    File.open(Rails.root.join("spec/fixtures/files/avatar.png")) do |file|
      manager.avatar.attach(io: file, filename: "avatar.png", content_type: "image/png")
    end
    manager.reload

    put user_registration_path, params: {
      user: {
        name: manager.name,
        email: manager.email,
        current_password: "password123",
        remove_avatar: "1"
      }
    }

    expect(response).to redirect_to(root_path)
    expect(manager.reload.avatar).not_to be_attached
  end
end
