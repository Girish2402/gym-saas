class Attendance < ApplicationRecord
  belongs_to :member
  belongs_to :organization
  belongs_to :class_session, optional: true
  
  validates :check_in_time, presence: true
  
  scope :for_member, ->(member_id) { where(member_id: member_id) }
  scope :for_organization, ->(org_id) { where(organization_id: org_id) }
  scope :today, -> { where('DATE(check_in_time) = ?', Date.current) }
  scope :this_month, -> {
    where('extract(year from check_in_time) = ? AND extract(month from check_in_time) = ?',
          Time.current.year, Time.current.month)
  }
  
  def duration_minutes
    return nil unless check_out_time
    
    ((check_out_time - check_in_time) / 60).round
  end
  
  def still_in_gym?
    check_out_time.nil?
  end
end
