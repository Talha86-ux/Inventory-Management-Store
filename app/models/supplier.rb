class Supplier < ApplicationRecord
  include ContactDetails

  belongs_to :company, optional: true
  has_many :products, dependent: :destroy
end
