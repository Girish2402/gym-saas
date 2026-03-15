class SubscriptionsController < ApplicationController
  before_action :set_member
  
  def new
    @active_subscription = @member.active_subscription
    @subscription = @member.subscriptions.build
    @memberships = @current_organization.memberships.active
    
    # Default start date to day after current expiry, or today if no active sub
    @default_start_date = @active_subscription ? @active_subscription.end_date + 1.day : Date.current
  end
  
  def create
    @membership = @current_organization.memberships.find(params[:subscription][:membership_id])
    @subscription = @member.subscriptions.build(subscription_params)
    @subscription.organization = @current_organization
    @subscription.amount_paid = @membership.price
    @subscription.end_date = @subscription.start_date + @membership.duration_in_days.days
    @subscription.status = :active
    
    if @subscription.save
      redirect_to member_path(@member), notice: "Membership successfully renewed with #{@membership.name}!"
    else
      @memberships = @current_organization.memberships.active
      render :new, status: :unprocessable_entity
    end
  end
  
  private
  
  def set_member
    @member = @current_organization.members.find(params[:member_id])
  end
  
  def subscription_params
    params.require(:subscription).permit(:membership_id, :start_date)
  end
end
