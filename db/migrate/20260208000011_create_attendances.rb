class CreateAttendances < ActiveRecord::Migration[7.1]
  def change
    create_table :attendances do |t|
      t.references :member, null: false, foreign_key: true
      t.references :organization, null: false, foreign_key: true
      t.references :class_session, foreign_key: true
      
      t.datetime :check_in_time, null: false
      t.datetime :check_out_time
      t.string :check_in_method # qr_code, manual, tablet
      t.text :notes
      
      t.timestamps
    end
    
    add_index :attendances, [:member_id, :check_in_time]
    add_index :attendances, [:organization_id, :check_in_time]

  end
end
