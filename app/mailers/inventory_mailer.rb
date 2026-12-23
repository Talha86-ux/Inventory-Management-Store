class InventoryMailer < ApplicationMailer
  def low_stock_alert(manager, company, products)
    @manager = manager
    @company = company
    @products = products
    @threshold = Product::LOW_STOCK_THRESHOLD

    mail(
      to: manager.email,
      subject: "Low stock alert for #{company.name}: #{products.size} #{'item'.pluralize(products.size)} #{products.size == 1 ? 'needs' : 'need'} attention"
    )
  end
end
