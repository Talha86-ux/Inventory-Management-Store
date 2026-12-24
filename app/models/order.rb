class Order < ApplicationRecord
  belongs_to :customer
  has_many :line_items, dependent: :destroy

  accepts_nested_attributes_for :line_items, allow_destroy: true, reject_if: :all_blank

  attr_accessor :customer_name, :customer_email, :customer_cnic

  before_validation :assign_invoice_no, on: :create

  validates :invoice_no, presence: true, uniqueness: true
  validates :invoice_date, presence: true
  validate :line_items_have_sufficient_stock

  def load_customer_details
    return unless customer

    self.customer_name = customer.name
    self.customer_email = customer.email
    self.customer_cnic = customer.cnic
  end

  private

  def assign_invoice_no
    self.invoice_no ||= (self.class.maximum(:invoice_no).to_i + 1)
  end

  def line_items_have_sufficient_stock
    requested = Hash.new(0)

    line_items.each do |item|
      next if item.marked_for_destruction? || item.product.blank?

      if item.quantity.to_i <= 0
        errors.add(:base, "Quantity must be greater than 0")
      end

      requested[item.product.to_s] += item.quantity.to_i
    end

    previously_reserved = reserved_quantities_in_database

    requested.each do |product_id, quantity|
      product = Product.find_by(id: product_id)
      unless product
        errors.add(:base, "Selected product is invalid")
        next
      end

      available = product.quantity.to_i + previously_reserved[product_id].to_i
      next if quantity <= available

      errors.add(:base, "#{product.title} only has #{available} in stock")
    end
  end

  def reserved_quantities_in_database
    return Hash.new(0) unless persisted?

    LineItem.where(order_id: id).each_with_object(Hash.new(0)) do |item, reserved|
      reserved[item.product.to_s] += item.quantity.to_i
    end
  end
end
