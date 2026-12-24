class Order < ApplicationRecord
  belongs_to :customer
  has_many :line_items, dependent: :destroy

  accepts_nested_attributes_for :line_items, allow_destroy: true, reject_if: :all_blank

  attr_accessor :customer_name, :customer_email, :customer_cnic

  before_validation :assign_invoice_no, on: :create

  validates :invoice_no, presence: true, uniqueness: true
  validates :invoice_date, presence: true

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
end
