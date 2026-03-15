# == Schema Information
#
# Table name: new_member_charges
#
#  id                :bigint           not null, primary key
#  billing_cycle_id  :bigint           not null
#  member_id         :bigint           not null
#  organization_id   :bigint           not null
#  member_name       :string           not null
#  member_join_date  :date             not null
#  charge_amount     :decimal(10, 2)   default(50.0), not null
#  charged_at        :datetime
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#

class NewMemberCharge < ApplicationRecord
  # Associations
  belongs_to :billing_cycle
  belongs_to :member
  belongs_to :organization
  
  # Validations
  validates :member_name, :member_join_date, :charge_amount, presence: true
  validates :member_id, uniqueness: { scope: :billing_cycle_id }
  validates :charge_amount, numericality: { greater_than: 0 }
  
  # Callbacks
  after_create :update_billing_cycle_totals
  
  # Scopes
  scope :for_organization, ->(org_id) { where(organization_id: org_id) }
  scope :for_billing_cycle, ->(cycle_id) { where(billing_cycle_id: cycle_id) }
  scope :charged, -> { where.not(charged_at: nil) }
  scope :pending, -> { where(charged_at: nil) }
  
  # Instance Methods
  def mark_as_charged!
    update!(charged_at: Time.current)
  end
  
  private
  
  def update_billing_cycle_totals
    billing_cycle.process_new_members if billing_cycle
  end
end
