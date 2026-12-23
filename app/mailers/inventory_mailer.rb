class InventoryMailer < ApplicationMailer
  def low_stock_alert(admin, products)
    @admin = admin
    @products = products
    @threshold = Product::LOW_STOCK_THRESHOLD

    mail(
      to: admin.email,
      subject: "Low stock alert: #{products.size} #{'item'.pluralize(products.size)} #{products.size == 1 ? 'needs' : 'need'} attention"
    )
  end
end
