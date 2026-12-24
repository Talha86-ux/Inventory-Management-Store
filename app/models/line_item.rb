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

  validates :currency, presence: true, inclusion: { in: CURRENCIES }

  def currency_label
    CURRENCY_LABELS[currency] || currency
  end

  private

  def set_default_currency
    self.currency = "PKR" if currency.blank?
  end
end
