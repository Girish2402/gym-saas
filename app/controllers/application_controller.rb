class ApplicationController < ActionController::Base
  before_action :authenticate_user!
  before_action :set_current_organization
  
  include Pundit::Authorization
  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized
  
  private
  
  def set_current_organization
    return unless user_signed_in?
    
    @current_organization = if current_user.super_admin?
      Organization.find_by(id: session[:organization_id]) || Organization.first
    else
      current_user.organization
    end
  end
  
  def user_not_authorized
    flash[:alert] = "You are not authorized to perform this action."
    redirect_to(request.referrer || root_path)
  end
end
