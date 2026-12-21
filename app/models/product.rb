class Product < ApplicationRecord
  LOW_STOCK_THRESHOLD = 5

  belongs_to :supplier, optional: true
  belongs_to :line_item, optional: true

  validates_presence_of :supplied_by

  def low_stock?
    quantity.to_i <= LOW_STOCK_THRESHOLD
  end
end

