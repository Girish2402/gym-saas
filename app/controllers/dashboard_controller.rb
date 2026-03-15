class DashboardController < ApplicationController
  def index
    @stats = calculate_stats
    @recent_members = recent_members
    @upcoming_classes = upcoming_classes
    @attendance_data = attendance_chart_data
    @revenue_data = revenue_chart_data
  end
  
  private
  
  def calculate_stats
    {
      total_members: @current_organization.members.count,
      active_members: @current_organization.members.active.count,
      new_this_month: @current_organization.new_members_this_month.count,
      total_revenue: calculate_total_revenue,
      classes_today: @current_organization.class_sessions.today.count,
      attendance_today: @current_organization.attendances.today.count,
      active_subscriptions: @current_organization.subscriptions.active.count,
      expiring_soon: @current_organization.subscriptions.expiring_soon.count
    }
  end
  
  def recent_members
    @current_organization.members
      .order(created_at: :desc)
      .limit(10)
  end
  
  def upcoming_classes
    @current_organization.class_sessions
      .upcoming
      .includes(:trainer)
      .limit(5)
  end
  
  def attendance_chart_data
    # Last 7 days attendance
    (6.days.ago.to_date..Date.current).map do |date|
      {
        date: date.strftime('%a'),
        count: @current_organization.attendances.where('DATE(check_in_time) = ?', date).count
      }
    end
  end
  
  def revenue_chart_data
    # Last 6 months revenue
    (5.months.ago.to_date..Date.current).map do |date|
      start_date = date.beginning_of_month
      {
        month: date.strftime('%b'),
        revenue: calculate_monthly_revenue(start_date.year, start_date.month)
      }
    end
  end
  
  def calculate_total_revenue
    @current_organization.subscriptions.sum(:amount_paid) +
    @current_organization.billing_cycles.paid.sum(:total_amount)
  end
  
  def calculate_monthly_revenue(year, month)
    subscription_revenue = @current_organization.subscriptions
      .where('extract(year from payment_date) = ? AND extract(month from payment_date) = ?', year, month)
      .sum(:amount_paid)
    
    billing_revenue = @current_organization.billing_cycles
      .where(year: year, month: month, status: :paid)
      .sum(:total_amount)
    
    subscription_revenue + billing_revenue
  end
end
