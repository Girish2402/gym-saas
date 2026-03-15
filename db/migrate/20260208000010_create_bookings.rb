class CreateBookings < ActiveRecord::Migration[7.1]
  def change
    create_table :bookings do |t|
      t.references :member, null: false, foreign_key: true
      t.references :class_session, null: false, foreign_key: true
      t.references :organization, null: false, foreign_key: true
      
      t.integer :status, default: 0 # 0: confirmed, 1: cancelled, 2: waitlist, 3: completed
      t.datetime :booked_at, null: false
      t.datetime :cancelled_at
      t.text :cancellation_reason
      
      t.boolean :checked_in, default: false
      t.datetime :checked_in_at
      
      t.timestamps
    end
    
    add_index :bookings, [:member_id, :class_session_id], unique: true, name: 'index_bookings_on_member_and_session'
    add_index :bookings, [:organization_id, :status]
    add_index :bookings, [:class_session_id, :status]
  end
end
