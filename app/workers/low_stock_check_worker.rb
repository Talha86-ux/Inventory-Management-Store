class LowStockCheckWorker
  include Sidekiq::Worker

  def perform
    products = Product.low_stock.includes(supplier: :company).to_a
    return if products.empty?

    User.where(role: "Admin").find_each do |admin|
      InventoryMailer.low_stock_alert(admin, products).deliver_now
    end
  end
end
