class Product < ApplicationRecord
  LOW_STOCK_THRESHOLD = 5

  belongs_to :supplier

  attr_accessor :supplier_name, :supplier_email, :supplier_cnic

  scope :low_stock, -> { where("quantity <= ?", LOW_STOCK_THRESHOLD).order(:title) }

  def low_stock?
    quantity.to_i <= LOW_STOCK_THRESHOLD
  end

  def load_supplier_details
    return unless supplier

    self.supplier_name = supplier.name
    self.supplier_email = supplier.email
    self.supplier_cnic = supplier.cnic
  end
end
