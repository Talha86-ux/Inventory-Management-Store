class LowStocksController < ApplicationController
  before_action :require_admin

  def index
    @products = Product.low_stock.includes(supplier: :company)
  end

  private

  def require_admin
    return if admin_user?

    redirect_to root_path, alert: "Only admins can view low stock alerts."
  end

  def admin_user?
    current_user.role == "Admin"
  end
end
