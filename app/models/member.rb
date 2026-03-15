# == Schema Information
#
# Table name: members
#
#  id                           :bigint           not null, primary key
#  organization_id              :bigint           not null
#  first_name                   :string           not null
#  last_name                    :string           not null
#  email                        :string
#  phone                        :string           not null
#  date_of_birth                :date
#  gender                       :integer
#  address                      :text
#  photo_url                    :string
#  join_date                    :date             not null
#  status                       :integer          default("active"), not null
#  member_id                    :string
#  emergency_contact_name       :string
#  emergency_contact_phone      :string
#  emergency_contact_relationship :string
#  medical_notes                :text
#  fitness_goals                :text
#  metadata                     :jsonb            default({})
#  created_at                   :datetime         not null
#  updated_at                   :datetime         not null
#

class Member < ApplicationRecord
  # Associations
  belongs_to :organization
  has_many :subscriptions, dependent: :destroy
  has_many :memberships, through: :subscriptions
  has_many :bookings, dependent: :destroy
  has_many :class_sessions, through: :bookings
  has_many :attendances, dependent: :destroy
  has_many :new_member_charges, dependent: :destroy
  
  # Enums
  enum status: { active: 0, inactive: 1, paused: 2, cancelled: 3 }
  enum gender: { male: 0, female: 1, other: 2 }
  
  # Virtual Attributes
  attr_accessor :membership_id

  # Validations
  validates :first_name, :last_name, :phone, :join_date, presence: true
  validates :membership_id, presence: true, on: :create
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true
  validates :phone, uniqueness: { scope: :organization_id }
  validates :member_id, uniqueness: { scope: :organization_id }, allow_nil: true
  
  # Callbacks
  before_create :generate_member_id
  after_create :create_billing_charge_if_applicable
  
  # Scopes
  scope :active, -> { where(status: :active) }
  scope :for_organization, ->(org_id) { where(organization_id: org_id) }
  scope :joined_in_month, ->(year, month) {
    where('extract(year from join_date) = ? AND extract(month from join_date) = ?', year, month)
  }
  scope :search, ->(query) {
    return all if query.blank?
    
    where(
      "first_name ILIKE :q OR last_name ILIKE :q OR (first_name || ' ' || last_name) ILIKE :q OR email ILIKE :q OR member_id ILIKE :q",
      q: "%#{query}%"
    )
  }
  
  # Instance Methods
  def full_name
    "#{first_name} #{last_name}"
  end
  
  def active_subscription
    subscriptions.where(status: :active).where('end_date >= ?', Date.current).first
  end
  
  def has_active_membership?
    active_subscription.present?
  end
  
  def age
    return nil unless date_of_birth
    ((Date.current - date_of_birth) / 365.25).floor
  end
  
  def qr_code_data
    "MEMBER:#{organization_id}:#{id}:#{member_id}"
  end
  
  private
  
  def generate_member_id
    return if member_id.present?
    
    # Generate unique member ID like GYM001, GYM002, etc.
    last_member = organization.members.order(:id).last
    next_number = last_member ? (last_member.member_id.gsub(/\D/, '').to_i + 1) : 1
    self.member_id = "GYM#{next_number.to_s.rjust(4, '0')}"
  end
  
  def create_billing_charge_if_applicable
    # This will be handled by the billing service
    # Called after member creation to add them to current month's billing
    Billing::CreateNewMemberChargeJob.perform_later(id) if Rails.env.production?
  end
end
