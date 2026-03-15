class Membership < ApplicationRecord
  belongs_to :organization
  has_many :subscriptions, dependent: :destroy
  has_many :members, through: :subscriptions
  
  enum membership_type: { regular: 0, personal_training: 1, day_pass: 2 }
  
  validates :name, :price, :duration_value, :duration_unit, presence: true
  validates :price, numericality: { greater_than: 0 }
  validates :duration_value, numericality: { greater_than: 0 }
  validates :duration_unit, inclusion: { in: %w[day month year] }
  
  scope :active, -> { where(active: true) }
  scope :for_organization, ->(org_id) { where(organization_id: org_id) }
  
  def duration_in_days
    case duration_unit
    when 'day' then duration_value
    when 'month' then duration_value * 30
    when 'year' then duration_value * 365
    end
  end
  
  def display_price
    "₹#{price}"
  end
end
