class AttachPartyDetailsToOrdersAndProducts < ActiveRecord::Migration[5.2]
  def up
    add_column :customers, :email, :string
    add_column :suppliers, :email, :string

    normalize_and_dedupe_cnics(:customers)
    normalize_and_dedupe_cnics(:suppliers)
    backfill_order_customers
    backfill_product_suppliers

    add_index :customers, [:company_id, :cnic], unique: true, name: "index_customers_on_company_id_and_cnic"
    add_index :suppliers, [:company_id, :cnic], unique: true, name: "index_suppliers_on_company_id_and_cnic"
  end

  def down
    remove_index :customers, name: "index_customers_on_company_id_and_cnic"
    remove_index :suppliers, name: "index_suppliers_on_company_id_and_cnic"
    remove_column :customers, :email
    remove_column :suppliers, :email
  end

  private

  def normalize_and_dedupe_cnics(table)
    rows = select_all("SELECT id, company_id, cnic FROM #{table} ORDER BY id")
    seen = {}

    rows.each do |row|
      normalized = normalize_cnic(row["cnic"])
      normalized = "UNKNOWN-#{row['id']}" if normalized.blank?

      key = [row["company_id"].to_s, normalized]
      if seen[key]
        normalized = "#{normalized}-#{row['id']}"
        key = [row["company_id"].to_s, normalized]
      end
      seen[key] = true

      execute "UPDATE #{table} SET cnic = #{quote(normalized)} WHERE id = #{row['id'].to_i}"
    end
  end

  def backfill_order_customers
    select_all("SELECT id, customer_id, customer_list FROM orders").each do |row|
      next if row["customer_id"].present?

      customer_id = resolve_customer_id(row["customer_list"])
      next unless customer_id

      execute "UPDATE orders SET customer_id = #{customer_id.to_i} WHERE id = #{row['id'].to_i}"
    end
  end

  def backfill_product_suppliers
    select_all("SELECT id, supplier_id, supplied_by FROM products").each do |row|
      next if row["supplier_id"].present?

      supplier_id = resolve_supplier_id(row["supplied_by"])
      next unless supplier_id

      execute "UPDATE products SET supplier_id = #{supplier_id.to_i} WHERE id = #{row['id'].to_i}"
    end
  end

  def resolve_customer_id(reference)
    resolve_party_id("customers", reference)
  end

  def resolve_supplier_id(reference)
    resolve_party_id("suppliers", reference)
  end

  def resolve_party_id(table, reference)
    value = reference.to_s.strip
    return if value.blank?

    if value.match?(/\A\d+\z/)
      found = select_value("SELECT id FROM #{table} WHERE id = #{value.to_i}")
      return found if found.present?
    end

    select_value("SELECT id FROM #{table} WHERE name = #{quote(value)} LIMIT 1")
  end

  def normalize_cnic(value)
    digits = value.to_s.gsub(/\D/, "")
    digits.presence || value.to_s.strip
  end
end
