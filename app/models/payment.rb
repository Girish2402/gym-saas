class Payment < ApplicationRecord
  belongs_to :organization
  belongs_to :billing_cycle, optional: true
  
  enum status: { pending: 0, completed: 1, failed: 2, refunded: 3 }
  
  validates :amount, presence: true
  validates :amount, numericality: { greater_than: 0 }
  
  scope :for_organization, ->(org_id) { where(organization_id: org_id) }
  scope :completed, -> { where(status: :completed) }
  scope :for_billing, -> { where(payment_type: 'billing') }
  
  def mark_as_completed!(gateway_data = {})
    update!(
      status: :completed,
      completed_at: Time.current,
      gateway_response: gateway_data
    )
  end
  
  def mark_as_failed!(reason)
    update!(
      status: :failed,
      failed_at: Time.current,
      failure_reason: reason
    )
  end
end
