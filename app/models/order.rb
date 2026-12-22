class Order < ApplicationRecord
  belongs_to :customer
  has_many :line_items, dependent: :destroy

  accepts_nested_attributes_for :line_items, allow_destroy: true, reject_if: :all_blank

  attr_accessor :customer_name, :customer_email, :customer_cnic

  def load_customer_details
    return unless customer

    self.customer_name = customer.name
    self.customer_email = customer.email
    self.customer_cnic = customer.cnic
  end
end
