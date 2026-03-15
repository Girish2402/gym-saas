class CreateSubscriptions < ActiveRecord::Migration[7.1]
  def change
    create_table :subscriptions do |t|
      t.references :member, null: false, foreign_key: true
      t.references :membership, null: false, foreign_key: true
      t.references :organization, null: false, foreign_key: true
      
      t.date :start_date, null: false
      t.date :end_date, null: false
      t.integer :status, default: 0, null: false # 0: active, 1: expired, 2: cancelled, 3: frozen
      t.boolean :auto_renew, default: false
      
      # Payment Information
      t.decimal :amount_paid, precision: 10, scale: 2
      t.string :payment_method
      t.date :payment_date
      t.string :invoice_number
      
      # Freeze tracking
      t.integer :frozen_days_used, default: 0
      t.date :freeze_start_date
      t.date :freeze_end_date
      
      t.timestamps
    end
    
    add_index :subscriptions, [:member_id, :status]
    add_index :subscriptions, [:organization_id, :status]
    add_index :subscriptions, :start_date
    add_index :subscriptions, :end_date
  end
end
