class ClassSession < ApplicationRecord
  belongs_to :organization
  belongs_to :trainer, class_name: 'User', optional: true
  has_many :bookings, dependent: :destroy
  has_many :members, through: :bookings
  has_many :attendances, dependent: :nullify
  
  enum status: { scheduled: 0, in_progress: 1, completed: 2, cancelled: 3 }
  
  validates :name, :start_time, :end_time, presence: true
  validates :capacity, numericality: { greater_than: 0 }
  validate :end_time_after_start_time
  
  scope :upcoming, -> { where('start_time >= ?', Time.current).where.not(status: :cancelled) }
  scope :today, -> { where('DATE(start_time) = ?', Date.current) }
  scope :for_trainer, ->(trainer_id) { where(trainer_id: trainer_id) }
  
  def available_slots
    capacity - bookings.where(status: :confirmed).count
  end
  
  def full?
    available_slots <= 0
  end
  
  def attendance_rate
    return 0 if bookings.confirmed.count.zero?
    
    (attendances.count.to_f / bookings.confirmed.count * 100).round(2)
  end
  
  private
  
  def end_time_after_start_time
    return if end_time.blank? || start_time.blank?
    
    errors.add(:end_time, "must be after start time") if end_time <= start_time
  end
end
