require "rails_helper"

RSpec.describe "Low stocks", type: :request do
  let(:supplier) { create(:supplier, name: "Acme Supply") }

  it "shows low stock items to admins" do
    admin = create(:user, :admin)
    create(:product, supplier: supplier, title: "Bat", quantity: 4)
    create(:product, supplier: supplier, title: "Helmet", quantity: 15)
    sign_in admin

    get low_stock_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include("Bat")
    expect(response.body).to include("4")
    expect(response.body).not_to include("Helmet")
  end

  it "keeps managers away from the admin low stock page" do
    manager = create(:user, :manager)
    sign_in manager

    get low_stock_path

    expect(response).to redirect_to(root_path)
  end
end
