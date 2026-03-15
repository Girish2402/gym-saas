class ClassSessionsController < ApplicationController
  before_action :set_class_session, only: [:show, :edit, :update, :destroy, :attendance_list]

  def index
    # Show classes for the current week by default
    @start_date = params[:start_date] ? Date.parse(params[:start_date]) : Date.current.beginning_of_week
    @end_date = @start_date.end_of_week
    
    @class_sessions = @current_organization.class_sessions
      .where(start_time: @start_date.beginning_of_day..@end_date.end_of_day)
      .includes(:trainer)
      .order(start_time: :asc)
  end

  def show
    @bookings = @class_session.bookings.includes(:member)
  end

  def new
    @class_session = @current_organization.class_sessions.build
    @class_session.start_time = Time.current.beginning_of_hour + 1.hour
    @class_session.end_time = @class_session.start_time + 1.hour
  end

  def create
    @class_session = @current_organization.class_sessions.build(class_session_params)
    
    if @class_session.save
      redirect_to class_sessions_path, notice: 'Class session created successfully.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @class_session.update(class_session_params)
      redirect_to class_sessions_path, notice: 'Class session updated successfully.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @class_session.destroy
    redirect_to class_sessions_path, notice: 'Class session cancelled successfully.'
  end
  
  def attendance_list
    @bookings = @class_session.bookings.includes(:member).order('members.first_name')
    render layout: false if params[:print]
  end

  private

  def set_class_session
    @class_session = @current_organization.class_sessions.find(params[:id])
  end

  def class_session_params
    params.require(:class_session).permit(:name, :description, :start_time, :end_time, :capacity, :trainer_id, :status)
  end
end
