class Subscription < ApplicationRecord
  belongs_to :member
  belongs_to :membership
  belongs_to :organization
  
  enum status: { active: 0, expired: 1, cancelled: 2, paused: 3 }
  
  validates :start_date, :end_date, :amount_paid, presence: true
  validates :amount_paid, numericality: { greater_than_or_equal_to: 0 }
  validate :end_date_after_start_date
  
  scope :active, -> { where(status: :active).where('end_date >= ?', Date.current) }
  scope :expiring_soon, ->(days = 7) {
    where(status: :active).where('end_date BETWEEN ? AND ?', Date.current, Date.current + days.days)
  }
  
  def duration_days
    (end_date - start_date).to_i
  end
  
  def days_remaining
    (end_date - Date.current).to_i
  end
  
  def expired?
    end_date < Date.current
  end
  
  private
  
  def end_date_after_start_date
    return if end_date.blank? || start_date.blank?
    
    errors.add(:end_date, "must be after start date") if end_date <= start_date
  end
end
