# == Schema Information
#
# Table name: organizations
#
#  id         :bigint           not null, primary key
#  name       :string           not null
#  email      :string
#  phone      :string
#  address    :text
#  logo_url   :string
#  timezone   :string           default("Asia/Kolkata")
#  currency   :string           default("INR")
#  active     :boolean          default(TRUE)
#  settings   :jsonb            default({})
#  created_at :datetime         not null
#  updated_at :datetime         not null
#

class Organization < ApplicationRecord
  # Associations
  has_many :users, dependent: :destroy
  has_many :members, dependent: :destroy
  has_many :memberships, dependent: :destroy
  has_many :subscriptions, dependent: :destroy
  has_many :class_sessions, dependent: :destroy
  has_many :bookings, dependent: :destroy
  has_many :attendances, dependent: :destroy
  has_many :billing_cycles, dependent: :destroy
  has_many :new_member_charges, dependent: :destroy
  has_many :payments, dependent: :destroy
  
  # Validations
  validates :name, presence: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true
  validates :timezone, presence: true
  validates :currency, presence: true
  
  # Scopes
  scope :active, -> { where(active: true) }
  
  # Instance Methods
  def owner
    users.find_by(role: :gym_owner)
  end
  
  def active_members_count
    members.where(status: :active).count
  end
  
  def new_members_this_month
    members.where('extract(year from join_date) = ? AND extract(month from join_date) = ?', 
                  Time.current.year, Time.current.month)
  end
end
