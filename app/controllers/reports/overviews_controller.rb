module Reports
  class OverviewsController < ApplicationController
    def show
      # Date Range
      @start_date = params[:start_date] ? Date.parse(params[:start_date]) : 30.days.ago.to_date
      @end_date = params[:end_date] ? Date.parse(params[:end_date]) : Date.current
      
      # Revenue Data
      @revenue_total = @current_organization.billing_cycles.where(start_date: @start_date..@end_date).sum(:total_amount)
      @revenue_chart_data = @current_organization.billing_cycles
        .where(start_date: @start_date..@end_date)
        .group("TO_CHAR(start_date, 'YYYY-MM')")
        .sum(:total_amount)
      
      # Member Growth
      @new_members_count = @current_organization.members.where(join_date: @start_date..@end_date).count
      @member_growth_chart_data = @current_organization.members
        .where(join_date: @start_date..@end_date)
        .group("DATE(join_date)")
        .count
        
      # Attendance
      @attendance_count = @current_organization.attendances.where(check_in_time: @start_date.beginning_of_day..@end_date.end_of_day).count
      @attendance_chart_data = @current_organization.attendances
        .where(check_in_time: @start_date.beginning_of_day..@end_date.end_of_day)
        .group("DATE(check_in_time)")
        .count
    end
  end
end
