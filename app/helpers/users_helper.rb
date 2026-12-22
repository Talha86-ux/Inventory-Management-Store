module UsersHelper
  def user_avatar_tag(user, size: 40, class_name: "")
    classes = ["user-avatar", class_name].reject(&:blank?).join(" ")
    style = "width: #{size}px; height: #{size}px; font-size: #{[size / 2.6, 12].max.round}px;"

    if user&.avatar&.attached?
      image_tag user.avatar, class: classes, style: style, alt: "#{user.name.presence || user.email} avatar"
    else
      content_tag :span, user&.initials.presence || "?", class: "#{classes} user-avatar-fallback", style: style, aria: { hidden: true }
    end
  end
end
