class BackfillAndIndexOrderInvoiceNumbers < ActiveRecord::Migration[5.2]
  def up
    next_no = select_value("SELECT MAX(invoice_no) FROM orders").to_i

    select_values("SELECT id FROM orders WHERE invoice_no IS NULL ORDER BY id").each do |id|
      next_no += 1
      execute("UPDATE orders SET invoice_no = #{next_no} WHERE id = #{id.to_i}")
    end

    add_index :orders, :invoice_no, unique: true
  end

  def down
    remove_index :orders, :invoice_no
  end
end
