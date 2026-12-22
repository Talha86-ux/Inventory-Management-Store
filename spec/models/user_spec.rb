require "rails_helper"

RSpec.describe User, type: :model do
  describe "#initials" do
    it "uses the first letters of the first and last name" do
      user = build(:user, name: "Alex Manager")

      expect(user.initials).to eq("AM")
    end

    it "falls back to the email when name is blank" do
      user = build(:user, name: nil, email: "alex@example.com")

      expect(user.initials).to eq("AL")
    end
  end

  describe "avatar" do
    it "can attach a profile picture" do
      user = create(:user, :manager)
      File.open(Rails.root.join("spec/fixtures/files/avatar.png")) do |file|
        user.avatar.attach(io: file, filename: "avatar.png", content_type: "image/png")
      end

      expect(user.avatar).to be_attached
    end

    it "purges the avatar when remove_avatar is set" do
      user = create(:user, :manager)
      File.open(Rails.root.join("spec/fixtures/files/avatar.png")) do |file|
        user.avatar.attach(io: file, filename: "avatar.png", content_type: "image/png")
      end

      user.update!(remove_avatar: "1")

      expect(user.reload.avatar).not_to be_attached
    end
  end
end
