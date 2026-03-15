# frozen_string_literal: true

module Billing
  class CycleProcessor
    attr_reader :organization, :year, :month, :billing_cycle
    
    def initialize(organization, year: Time.current.year, month: Time.current.month)
      @organization = organization
      @year = year
      @month = month
    end
    
    def process
      create_or_update_billing_cycle
      find_and_charge_new_members
      generate_invoice if should_generate_invoice?
      initiate_payment if should_initiate_payment?
      
      billing_cycle
    end
    
    private
    
    def create_or_update_billing_cycle
      start_date = Date.new(year, month, 1)
      end_date = start_date.end_of_month
      
      @billing_cycle = BillingCycle.find_or_create_by!(
        organization: organization,
        year: year,
        month: month
      ) do |cycle|
        cycle.start_date = start_date
        cycle.end_date = end_date
        cycle.charge_per_member = 50.0 # ₹50 per new member
        cycle.status = :pending
      end
    end
    
    def find_and_charge_new_members
      # Find members who joined in this billing period
      new_members = organization.members.joined_in_month(year, month)
      
      new_members.each do |member|
        # Check if member already has a charge (prevent double charging)
        next if NewMemberCharge.exists?(member_id: member.id)
        
        create_charge_for_member(member)
      end
      
      update_billing_totals
    end
    
    def create_charge_for_member(member)
      billing_cycle.new_member_charges.create!(
        member: member,
        organization: organization,
        member_name: member.full_name,
        member_join_date: member.join_date,
        charge_amount: billing_cycle.charge_per_member,
        charged_at: Time.current
      )
    end
    
    def update_billing_totals
      billing_cycle.update!(
        new_member_count: billing_cycle.new_member_charges.count,
        total_amount: billing_cycle.new_member_charges.sum(:charge_amount)
      )
    end
    
    def should_generate_invoice?
      billing_cycle.pending? && billing_cycle.total_amount > 0
    end
    
    def generate_invoice
      billing_cycle.generate_invoice
    end
    
    def should_initiate_payment?
      billing_cycle.invoiced? && billing_cycle.total_amount > 0
    end
    
    def initiate_payment
      PaymentService.new(billing_cycle).create_payment_order
    end
  end
end
