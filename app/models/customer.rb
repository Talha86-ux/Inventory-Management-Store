class Customer < ApplicationRecord
  include ContactDetails

  belongs_to :company
  has_many :orders, dependent: :destroy
end
