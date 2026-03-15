class CreateMembers < ActiveRecord::Migration[7.1]
  def change
    create_table :members do |t|
      t.references :organization, null: false, foreign_key: true
      
      # Personal Information
      t.string :first_name, null: false
      t.string :last_name, null: false
      t.string :email
      t.string :phone, null: false
      t.date :date_of_birth
      t.integer :gender # 0: male, 1: female, 2: other
      t.text :address
      t.string :photo_url
      
      # Membership Details
      t.date :join_date, null: false
      t.integer :status, default: 0, null: false # 0: active, 1: inactive, 2: frozen, 3: cancelled
      t.string :member_id # Unique identifier for the gym
      
      # Emergency Contact
      t.string :emergency_contact_name
      t.string :emergency_contact_phone
      t.string :emergency_contact_relationship
      
      # Health Information
      t.text :medical_notes
      t.text :fitness_goals
      
      # Additional
      t.jsonb :metadata, default: {}
      
      t.timestamps
    end
    
    add_index :members, [:organization_id, :member_id], unique: true
    add_index :members, [:organization_id, :phone]
    add_index :members, [:organization_id, :email]
    add_index :members, [:organization_id, :status]
    add_index :members, :join_date
  end
end
