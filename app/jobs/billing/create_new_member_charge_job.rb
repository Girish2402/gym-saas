# frozen_string_literal: true

module Billing
  class CreateNewMemberChargeJob < ApplicationJob
    queue_as :default
    
    # Called when a new member is created
    def perform(member_id)
      member = Member.find(member_id)
      organization = member.organization
      
      # Get or create current month's billing cycle
      billing_cycle = BillingCycle.find_or_create_by!(
        organization: organization,
        year: member.join_date.year,
        month: member.join_date.month
      ) do |cycle|
        start_date = Date.new(member.join_date.year, member.join_date.month, 1)
        cycle.start_date = start_date
        cycle.end_date = start_date.end_of_month
        cycle.charge_per_member = 50.0
      end
      
      # Create charge for this member (only if not already charged)
      return if NewMemberCharge.exists?(member_id: member.id)
      
      NewMemberCharge.create!(
        billing_cycle: billing_cycle,
        member: member,
        organization: organization,
        member_name: member.full_name,
        member_join_date: member.join_date,
        charge_amount: 50.0,
        charged_at: Time.current
      )
      
      # Update billing cycle totals
      billing_cycle.process_new_members
    end
  end
end
