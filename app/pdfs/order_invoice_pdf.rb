require "prawn"
require "prawn/table"

class OrderInvoicePdf
  def initialize(order)
    @order = order
  end

  def render
    Prawn::Document.new(page_size: "A4", margin: 48) do |pdf|
      pdf.text "Invoice", size: 22, style: :bold
      pdf.move_down 8
      pdf.text "Invoice No: #{@order.invoice_no}"
      pdf.text "Invoice Date: #{@order.invoice_date}"
      pdf.text "Company: #{company_name}"
      pdf.move_down 12
      pdf.text "Customer", style: :bold
      pdf.text customer_name
      pdf.text "Email: #{customer_email}"
      pdf.text "CNIC: #{customer_cnic}"
      pdf.move_down 16
      pdf.table(line_item_rows, header: true, width: pdf.bounds.width) do
        row(0).font_style = :bold
        columns(1..3).align = :right
      end
      pdf.move_down 16
      pdf.text "Subtotal: #{money(subtotal, invoice_currency)}", align: :right
      pdf.text "Tax (#{@order.tax}%): #{money(tax_amount, invoice_currency)}", align: :right
      pdf.text "Total: #{money(total, invoice_currency)}", align: :right, style: :bold
    end.render
  end

  private

  def company_name
    @order.customer&.company&.name.presence || "—"
  end

  def customer_name
    @order.customer&.name.presence || "—"
  end

  def customer_email
    @order.customer&.email.presence || "—"
  end

  def customer_cnic
    @order.customer&.cnic.presence || "—"
  end

  def line_item_rows
    rows = [["Product", "Price", "Quantity", "Line Total"]]
    @order.line_items.each do |item|
      line_total = item.price.to_d * item.quantity.to_i
      rows << [product_label(item), money(item.price, item.currency), item.quantity.to_s, money(line_total, item.currency)]
    end
    rows
  end

  def product_label(item)
    Product.find_by(id: item.product)&.title || item.product.to_s.presence || "—"
  end

  def subtotal
    @order.line_items.sum { |item| item.price.to_d * item.quantity.to_i }
  end

  def tax_amount
    subtotal * (@order.tax.to_d / 100)
  end

  def total
    subtotal + tax_amount
  end

  def invoice_currency
    currencies = @order.line_items.map(&:currency).compact.uniq
    currencies.one? ? currencies.first : nil
  end

  def money(value, currency = nil)
    amount = format("%.2f", value.to_d)
    label = LineItem::CURRENCY_LABELS[currency.to_s]
    label.present? ? "#{amount} #{label}" : amount
  end
end
