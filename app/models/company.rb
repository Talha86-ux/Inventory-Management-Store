class Company < ApplicationRecord
  belongs_to :user
  has_many :suppliers
  has_many :customers

  def assigned_manager
    return if assign_manager.blank?

    User.find_by(id: assign_manager)
  end

  def low_stock_products
    Product.low_stock.joins(:supplier).where(suppliers: { company_id: id })
  end
end
