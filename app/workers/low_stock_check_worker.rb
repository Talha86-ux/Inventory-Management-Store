class LowStockCheckWorker
  include Sidekiq::Worker

  def perform
    Company.find_each do |company|
      products = company.low_stock_products.includes(:supplier).to_a
      next if products.empty?

      manager = company.assigned_manager
      next if manager.blank? || manager.email.blank?

      InventoryMailer.low_stock_alert(manager, company, products).deliver_now
    end
  end
end
