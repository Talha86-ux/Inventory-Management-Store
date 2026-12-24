module ApplicationHelper
  def admin?
    user_signed_in? && current_user.role == "Admin"
  end

  def manager?
    user_signed_in? && current_user.role == "Manager"
  end

  def current_company
    return @current_company if defined?(@current_company)
    return @current_company = nil unless user_signed_in?

    @current_company = Company.find_by(assign_manager: current_user.id) ||
                       Company.find_by(assign_manager: current_user.id.to_s)
  end

  def nav_link_class(section)
    ["nav-link", ("active" if nav_section_active?(section))].compact.join(" ")
  end

  def required_label(form, attribute, text = nil, options = {})
    css = ["form-label", options[:class]].compact.join(" ")
    form.label attribute, class: css do
      safe_join([
        text.presence || attribute.to_s.humanize,
        content_tag(:abbr, "*", class: "required-mark", title: "Required")
      ], " ")
    end
  end

  def flash_alert_class(type)
    case type.to_s
    when "notice", "success"
      "alert-success"
    when "alert", "error"
      "alert-danger"
    else
      "alert-info"
    end
  end

  def manager_display_name(manager_id)
    return "Not assigned" if manager_id.blank?

    User.find_by(id: manager_id)&.name || "Not assigned"
  end

  def supplier_link(product)
    supplier = product.supplier
    return "—" if supplier.blank?

    link_to supplier.name.presence || "Supplier", company_supplier_path(supplier.company_id, supplier)
  end

  def customer_link(order)
    customer = order.customer
    return "—" if customer.blank?

    link_to customer.name.presence || "Customer", company_customer_path(customer.company_id, customer)
  end

  def line_item_product_label(line_item)
    ref = line_item.product
    return "—" if ref.blank?

    Product.find_by(id: ref)&.title || ref.to_s
  end

  def order_product_options(products, order = nil)
    reserved = Hash.new(0)
    if order&.persisted?
      order.line_items.each do |item|
        reserved[item.product.to_s] += item.quantity.to_i
      end
    end

    products.map do |product|
      available = product.quantity.to_i + reserved[product.id.to_s].to_i
      ["#{product.title} (#{available} available)", product.id]
    end
  end

  def currency_options
    LineItem::CURRENCIES.map { |code| [LineItem::CURRENCY_LABELS[code], code] }
  end

  def currency_label(code)
    LineItem::CURRENCY_LABELS[code.to_s] || code.to_s.presence || "—"
  end

  def format_money(amount, currency)
    "#{number_with_precision(amount.to_d, precision: 2, delimiter: ",")} #{currency_label(currency)}"
  end

  def order_currency(order)
    currencies = order.line_items.map(&:currency).compact.uniq
    currencies.one? ? currencies.first : nil
  end

  def delete_button(path, name:)
    button_tag "Delete",
               type: "button",
               class: "btn btn-sm btn-outline-danger",
               data: {
                 bs_toggle: "modal",
                 bs_target: "#confirmDeleteModal",
                 delete_url: path,
                 delete_name: name
               }
  end

  def nav_section_active?(section)
    path = request.path

    case section.to_sym
    when :employees
      path == "/" || path.start_with?("/edit_users")
    when :add_manager
      path.start_with?("/users/new")
    when :companies
      path == "/companies" || path.match?(%r{\A/companies/\d+(/edit)?\z})
    when :low_stock
      path.match?(%r{\A/companies/\d+/products/low_stock\z})
    when :products
      (path.include?("/products") && !path.end_with?("/products/low_stock")) || path.include?("/suppliers")
    when :orders
      path.start_with?("/orders") || path.include?("/customers")
    when :profile
      path.start_with?("/users/edit")
    when :sign_up
      path.start_with?("/users/sign_up")
    when :sign_in
      path.start_with?("/users/sign_in")
    else
      false
    end
  end
end
