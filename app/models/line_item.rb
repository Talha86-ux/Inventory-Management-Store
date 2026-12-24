class LineItem < ApplicationRecord
  CURRENCIES = %w[EUR USD GBP PKR].freeze
  CURRENCY_LABELS = {
    "EUR" => "Euro",
    "USD" => "Dollar",
    "GBP" => "Pound",
    "PKR" => "PKR"
  }.freeze

  belongs_to :order, optional: true

  after_initialize :set_default_currency
  after_create :decrease_product_stock
  after_update :rebalance_product_stock
  after_destroy :restore_product_stock

  validates :currency, presence: true, inclusion: { in: CURRENCIES }
  validates :quantity, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true
  validate :stock_available

  def currency_label
    CURRENCY_LABELS[currency] || currency
  end

  private

  def set_default_currency
    self.currency = "PKR" if currency.blank?
  end

  def stock_available
    return if product.blank? || quantity.blank? || marked_for_destruction?

    record = Product.find_by(id: product)
    unless record
      errors.add(:product, "is invalid")
      return
    end

    available = record.quantity.to_i
    if persisted? && product_in_database.to_s == product.to_s
      available += quantity_in_database.to_i
    end

    return if quantity.to_i <= available

    errors.add(:quantity, "exceeds available stock for #{record.title} (#{available})")
  end

  def decrease_product_stock
    adjust_product_stock(product, -quantity.to_i)
  end

  def restore_product_stock
    adjust_product_stock(product, quantity.to_i)
  end

  def rebalance_product_stock
    if saved_change_to_product?
      adjust_product_stock(product_before_last_save, quantity_before_last_save.to_i)
      adjust_product_stock(product, -quantity.to_i)
    elsif saved_change_to_quantity?
      adjust_product_stock(product, quantity_before_last_save.to_i - quantity.to_i)
    end
  end

  def adjust_product_stock(product_id, delta)
    return if product_id.blank? || delta.to_i.zero?

    record = Product.find_by(id: product_id)
    return unless record

    record.with_lock do
      new_quantity = record.quantity.to_i + delta.to_i
      if new_quantity.negative?
        errors.add(:quantity, "exceeds available stock for #{record.title} (#{record.quantity.to_i})")
        raise ActiveRecord::RecordInvalid, self
      end

      record.update!(quantity: new_quantity)
    end
  end
end
