class CreateMemberships < ActiveRecord::Migration[7.1]
  def change
    create_table :memberships do |t|
      t.references :organization, null: false, foreign_key: true
      
      t.string :name, null: false
      t.text :description
      t.decimal :price, precision: 10, scale: 2, null: false
      t.integer :duration_value, null: false # e.g., 1, 3, 6, 12
      t.string :duration_unit, null: false # day, month, year
      t.integer :membership_type, default: 0 # 0: regular, 1: personal_training, 2: day_pass
      
      # Access Permissions
      t.jsonb :class_limits, default: {} # {"yoga": 4, "crossfit": 8} per period
      t.time :access_start_time
      t.time :access_end_time
      t.boolean :weekend_access, default: true
      
      # Additional Benefits
      t.text :benefits
      t.boolean :active, default: true
      t.integer :max_freeze_days, default: 0
      
      t.timestamps
    end
    
    add_index :memberships, [:organization_id, :active]
    add_index :memberships, :name
  end
end
