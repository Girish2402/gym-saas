class CreateClassSessions < ActiveRecord::Migration[7.1]
  def change
    create_table :class_sessions do |t|
      t.references :organization, null: false, foreign_key: true
      t.references :trainer, foreign_key: { to_table: :users }
      
      t.string :name, null: false
      t.text :description
      t.string :class_type # yoga, crossfit, zumba, spin, etc.
      t.integer :capacity, default: 20
      t.integer :duration_minutes, default: 60
      
      # Scheduling
      t.datetime :start_time, null: false
      t.datetime :end_time, null: false
      t.boolean :recurring, default: false
      t.string :recurrence_pattern # weekly, daily, etc.
      t.jsonb :recurrence_days, default: [] # [1, 3, 5] for Mon, Wed, Fri
      
      # Virtual class support
      t.boolean :virtual, default: false
      t.string :meeting_link
      
      t.integer :status, default: 0 # 0: scheduled, 1: in_progress, 2: completed, 3: cancelled
      
      t.timestamps
    end
    
    add_index :class_sessions, [:organization_id, :start_time]
    add_index :class_sessions, [:organization_id, :class_type]

  end
end
