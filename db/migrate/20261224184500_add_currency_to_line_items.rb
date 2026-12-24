class AddCurrencyToLineItems < ActiveRecord::Migration[5.2]
  def change
    add_column :line_items, :currency, :string, null: false, default: "PKR"
  end
end
