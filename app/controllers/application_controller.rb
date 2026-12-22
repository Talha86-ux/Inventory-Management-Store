class ApplicationController < ActionController::Base
  before_action :authenticate_user!, unless: :devise_controller?
  before_action :configure_permitted_parameters, if: :devise_controller?

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [:name, :role, :id])
    devise_parameter_sanitizer.permit(:account_update, keys: [:name, :role, :id, :avatar, :remove_avatar])
  end

  helper_method :current_company

  def current_company
    return @current_company if defined?(@current_company)
    return @current_company = nil unless user_signed_in?

    @current_company = Company.find_by(assign_manager: current_user.id) ||
                       Company.find_by(assign_manager: current_user.id.to_s)
  end
end
