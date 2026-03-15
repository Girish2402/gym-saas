# == Schema Information
#
# Table name: billing_cycles
#
#  id                  :bigint           not null, primary key
#  organization_id     :bigint           not null
#  start_date          :date             not null
#  end_date            :date             not null
#  year                :integer          not null
#  month               :integer          not null
#  new_member_count    :integer          default(0)
#  charge_per_member   :decimal(10, 2)   default(50.0)
#  total_amount        :decimal(10, 2)   default(0.0)
#  status              :integer          default("pending")
#  invoice_number      :string
#  payment_gateway_id  :string
#  invoiced_at         :datetime
#  paid_at             :datetime
#  created_at          :datetime         not null
#  updated_at          :datetime         not null
#

class BillingCycle < ApplicationRecord
  # Associations
  belongs_to :organization
  has_many :new_member_charges, dependent: :destroy
  has_many :members, through: :new_member_charges
  has_many :payments, dependent: :destroy
  
  # Enums
  enum status: { pending: 0, invoiced: 1, paid: 2, failed: 3 }
  
  # Validations
  validates :organization_id, :start_date, :end_date, :year, :month, presence: true
  validates :month, uniqueness: { scope: [:organization_id, :year] }
  validates :charge_per_member, numericality: { greater_than_or_equal_to: 0 }
  validates :total_amount, numericality: { greater_than_or_equal_to: 0 }
  
  # Callbacks
  before_save :calculate_total_amount
  
  # Scopes
  scope :for_organization, ->(org_id) { where(organization_id: org_id) }
  scope :for_month, ->(year, month) { where(year: year, month: month) }
  scope :unpaid, -> { where.not(status: :paid) }
  
  # Class Methods
  def self.create_for_month(organization, year, month)
    start_date = Date.new(year, month, 1)
    end_date = start_date.end_of_month
    
    cycle = find_or_create_by!(
      organization: organization,
      year: year,
      month: month
    ) do |c|
      c.start_date = start_date
      c.end_date = end_date
      c.charge_per_member = 50.0 # ₹50 per new member
    end
    
    cycle.process_new_members
    cycle
  end
  
  # Instance Methods
  def process_new_members
    # Find all members who joined in this billing period
    # and haven't been charged before
    new_members = organization.members.joined_in_month(year, month)
    
    new_members.each do |member|
      # Check if member already has a charge (shouldn't charge twice)
      next if NewMemberCharge.exists?(member_id: member.id)
      
      new_member_charges.create!(
        member: member,
        organization: organization,
        member_name: member.full_name,
        member_join_date: member.join_date,
        charge_amount: charge_per_member
      )
    end
    
    update(new_member_count: new_member_charges.count)
    calculate_total_amount
    save
  end
  
  def calculate_total_amount
    self.total_amount = new_member_count * charge_per_member
  end
  
  def generate_invoice
    self.invoice_number = "INV-#{organization.id}-#{year}#{month.to_s.rjust(2, '0')}-#{id}"
    self.invoiced_at = Time.current
    self.status = :invoiced
    save
  end
  
  def mark_as_paid!(payment)
    update!(
      status: :paid,
      paid_at: Time.current,
      payment_gateway_id: payment.gateway_payment_id
    )
  end
  
  def should_charge?
    total_amount > 0
  end
  
  def period_label
    Date::MONTHNAMES[month] + " #{year}"
  end
  
  def total_amount_with_tax
    (total_amount * 1.18).round(2)
  end
end
