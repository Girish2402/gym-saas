class AttendancesController < ApplicationController
  def index
    @recent_attendances = @current_organization.attendances.includes(:member).order(created_at: :desc).limit(50)
    @today_count = @current_organization.attendances.where(check_in_time: Date.today.all_day).count
    @this_week_count = @current_organization.attendances.where(check_in_time: Date.today.beginning_of_week..Date.today.end_of_week).count
  end

  def create
    @member = @current_organization.members.find_by(id: params[:member_id])
    
    if @member
      @attendance = @current_organization.attendances.new(
        member: @member,
        check_in_time: Time.current,
        check_in_method: params[:check_in_method] || 'manual'
      )
      
      if @attendance.save
        redirect_to attendances_path, notice: "#{@member.first_name} checked in successfully!"
      else
        redirect_to attendances_path, alert: "Check-in failed: #{@attendance.errors.full_messages.join(', ')}"
      end
    else
      redirect_to attendances_path, alert: "Member not found."
    end
  end

  def quick_check_in
  end
  
  def process_check_in
    if params[:query].present?
      # Search by name, email, or phone
      @members = @current_organization.members.active.where(
        "first_name ILIKE :q OR last_name ILIKE :q OR email ILIKE :q OR phone_number ILIKE :q", 
        q: "%#{params[:query]}%"
      ).limit(10)
    end
    
    respond_to do |format|
      format.turbo_stream
      format.html { render :quick_check_in }
    end
  end
  
  def scan_qr
    # Placeholder view for QR scanner
  end
end
