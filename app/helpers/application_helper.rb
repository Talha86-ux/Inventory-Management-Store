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

  def supplier_display_name(supplied_by)
    return "—" if supplied_by.blank?

    Supplier.find_by(id: supplied_by)&.name || supplied_by.to_s
  end

  def customer_display_name(customer_ref)
    return "—" if customer_ref.blank?

    Customer.find_by(id: customer_ref)&.name || "Unknown"
  end

  def line_item_product_label(line_item)
    ref = line_item.product
    return "—" if ref.blank?

    Product.find_by(id: ref)&.title || ref.to_s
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

  def user_avatar_tag(user, size: 40, class_name: "")
    classes = ["user-avatar", class_name].reject(&:blank?).join(" ")
    style = "width: #{size}px; height: #{size}px; font-size: #{[size / 2.6, 12].max.round}px;"

    if user&.avatar&.attached?
      image_tag user.avatar, class: classes, style: style, alt: "#{user.name.presence || user.email} avatar"
    else
      content_tag :span, user&.initials.presence || "?", class: "#{classes} user-avatar-fallback", style: style, aria: { hidden: true }
    end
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
    when :customers
      path.include?("/customers")
    when :suppliers
      path.include?("/suppliers")
    when :products
      path.include?("/products")
    when :orders
      path.start_with?("/orders")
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
