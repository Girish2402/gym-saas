class MembersController < ApplicationController
  before_action :set_member, only: [:show, :edit, :update, :destroy, :activate, :deactivate, :freeze, :qr_code]
  
  def index
    @members = @current_organization.members
      .search(params[:q])
      .includes(:subscriptions, :memberships)
      .order(created_at: :desc)
      .page(params[:page])
  end
  
  def show
    @active_subscription = @member.active_subscription
    @attendance_history = @member.attendances.order(check_in_time: :desc).limit(20)
    @upcoming_bookings = @member.bookings.includes(:class_session).where('class_sessions.start_time > ?', Time.current)
  end
  
  def new
    @member = @current_organization.members.build
    @memberships = @current_organization.memberships.active
  end
  
  def create
    @member = @current_organization.members.build(member_params)
    @memberships = @current_organization.memberships.active
    
    Member.transaction do
      if @member.save
        membership = @current_organization.memberships.find(@member.membership_id)
        
        @member.subscriptions.create!(
          membership: membership,
          organization: @current_organization,
          start_date: @member.join_date,
          end_date: @member.join_date + membership.duration_in_days.days,
          amount_paid: membership.price,
          status: :active
        )
        
        redirect_to @member, notice: 'Member successfully created and subscribed!'
        return
      else
        render :new, status: :unprocessable_entity
        raise ActiveRecord::Rollback
      end
    end
  end
  
  def edit
  end
  
  def update
    if @member.update(member_params)
      redirect_to @member, notice: 'Member successfully updated!'
    else
      render :edit, status: :unprocessable_entity
    end
  end
  
  def destroy
    @member.update(status: :cancelled)
    redirect_to members_path, notice: 'Member cancelled successfully!'
  end
  
  def activate
    @member.update(status: :active)
    redirect_to @member, notice: 'Member activated!'
  end
  
  def deactivate
    @member.update(status: :inactive)
    redirect_to @member, notice: 'Member deactivated!'
  end
  
  def freeze
    @member.update(status: :frozen)
    redirect_to @member, notice: 'Member frozen!'
  end
  
  def qr_code
    require 'rqrcode'
    
    @qr_code = RQRCode::QRCode.new(@member.qr_code_data)
    
    respond_to do |format|
      format.html
      format.svg do
        render inline: @qr_code.as_svg(
          offset: 0,
          color: '000',
          shape_rendering: 'crispEdges',
          module_size: 6
        ), content_type: 'image/svg+xml'
      end
    end
  end
  
  private
  
  def set_member
    @member = @current_organization.members.find(params[:id])
  end
  
  def member_params
    params.require(:member).permit(
      :first_name, :last_name, :email, :phone, :date_of_birth, :gender,
      :address, :join_date, :emergency_contact_name, :emergency_contact_phone,
      :emergency_contact_relationship, :medical_notes, :fitness_goals, :photo_url,
      :membership_id
    )
  end
end
