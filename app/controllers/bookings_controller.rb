class BookingsController < ApplicationController
  before_action :set_class_session, only: [:create, :destroy]

  def create
    @member = @current_organization.members.find(params[:member_id])
    @booking = @class_session.bookings.build(
      member: @member,
      organization: @current_organization,
      booked_at: Time.current,
      status: :confirmed
    )

    authorize @booking

    if @class_session.full?
      redirect_to @class_session, alert: 'This class is already full.'
    elsif @booking.save
      redirect_to @class_session, notice: 'Member has been successfully booked for this class.'
    else
      redirect_to @class_session, alert: @booking.errors.full_messages.to_sentence
    end
  end

  def destroy
    @booking = @class_session.bookings.find(params[:id])
    authorize @booking
    
    @booking.destroy
    redirect_to @class_session, notice: 'Booking was successfully removed.'
  end

  private

  def set_class_session
    @class_session = @current_organization.class_sessions.find(params[:class_session_id])
  end
end
