class OrganizationsController < ApplicationController
  before_action :authenticate_super_admin!
  
  def index
    @organizations = Organization.all.order(created_at: :desc)
    
    # Calculate global metrics
    @total_gyms = @organizations.count
    @total_members = Member.count
    @total_revenue = BillingCycle.paid.sum(:total_amount)
  end

  def show
    @organization = Organization.find(params[:id])
    @billing_cycles = @organization.billing_cycles.order(year: :desc, month: :desc)
    
    # Switch context for super admin to view this gym's dashboard data if needed
    # session[:organization_id] = @organization.id
  end

  private

  def authenticate_super_admin!
    unless current_user.super_admin?
      flash[:alert] = "Access denied. Super Admin privileges required."
      redirect_to root_path
    end
  end
end
