# frozen_string_literal: true

class MonthlyBillingJob < ApplicationJob
  queue_as :critical
  
  # This job runs automatically on the last day of each month at 11:59 PM
  # Schedule in config/schedule.rb or use Sidekiq-cron
  
  def perform(year = Time.current.year, month = Time.current.month)
    Organization.active.find_each do |organization|
      process_organization_billing(organization, year, month)
    end
  end
  
  private
  
  def process_organization_billing(organization, year, month)
    Billing::CycleProcessor.new(organization, year: year, month: month).process
  rescue => e
    # Log error and notify admins
    Rails.logger.error("Billing failed for Organization #{organization.id}: #{e.message}")
    notify_billing_error(organization, e)
  end
  
  def notify_billing_error(organization, error)
    # Send error notification to super admin
    AdminMailer.billing_error(organization, error).deliver_later
  end
end
