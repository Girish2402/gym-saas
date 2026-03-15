class Booking < ApplicationRecord
  belongs_to :member
  belongs_to :class_session
  belongs_to :organization
  
  enum status: { confirmed: 0, cancelled: 1, waitlist: 2, completed: 3 }
  
  validates :booked_at, presence: true
  validates :member_id, uniqueness: { scope: :class_session_id }
  
  scope :for_member, ->(member_id) { where(member_id: member_id) }
  scope :for_class, ->(class_id) { where(class_session_id: class_id) }
  scope :confirmed, -> { where(status: :confirmed) }
  
  def cancel!(reason = nil)
    update!(
      status: :cancelled,
      cancelled_at: Time.current,
      cancellation_reason: reason
    )
  end
  
  def check_in!
    update!(checked_in: true, checked_in_at: Time.current)
  end
end
