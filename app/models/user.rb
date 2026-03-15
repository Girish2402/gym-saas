# == Schema Information
#
# Table name: users
#
#  id                     :bigint           not null, primary key
#  email                  :string           not null
#  encrypted_password     :string           not null
#  reset_password_token   :string
#  reset_password_sent_at :datetime
#  remember_created_at    :datetime
#  sign_in_count          :integer          default(0), not null
#  current_sign_in_at     :datetime
#  last_sign_in_at        :datetime
#  current_sign_in_ip     :string
#  last_sign_in_ip        :string
#  first_name             :string
#  last_name              :string
#  phone                  :string
#  role                   :integer          default("member"), not null
#  organization_id        :bigint
#  active                 :boolean          default(TRUE)
#  created_at             :datetime         not null
#  updated_at             :datetime         not null
#

class User < ApplicationRecord
  # Include default devise modules
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :trackable, :validatable
  
  # Associations
  belongs_to :organization, optional: true
  has_many :class_sessions, foreign_key: :trainer_id, dependent: :nullify
  
  # Enums
  enum role: {
    member: 0,
    staff: 1,
    trainer: 2,
    gym_owner: 3,
    super_admin: 4
  }
  
  # Validations
  validates :email, presence: true, uniqueness: true
  validates :first_name, presence: true
  validates :role, presence: true
  validates :organization_id, presence: true, unless: :super_admin?
  
  # Scopes
  scope :active, -> { where(active: true) }
  scope :for_organization, ->(org_id) { where(organization_id: org_id) }
  
  # Instance Methods
  def full_name
    "#{first_name} #{last_name}".strip
  end
  
  def can_manage_organization?
    gym_owner? || super_admin?
  end
  
  def can_manage_classes?
    trainer? || gym_owner? || super_admin?
  end
end
