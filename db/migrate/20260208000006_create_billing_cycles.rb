class CreateBillingCycles < ActiveRecord::Migration[7.1]
  def change
    create_table :billing_cycles do |t|
      t.references :organization, null: false, foreign_key: true
      
      t.date :start_date, null: false
      t.date :end_date, null: false
      t.integer :year, null: false
      t.integer :month, null: false
      
      t.integer :new_member_count, default: 0
      t.decimal :charge_per_member, precision: 10, scale: 2, default: 50.0
      t.decimal :total_amount, precision: 10, scale: 2, default: 0.0
      
      t.integer :status, default: 0 # 0: pending, 1: invoiced, 2: paid, 3: failed
      t.string :invoice_number
      t.string :payment_gateway_id
      t.datetime :invoiced_at
      t.datetime :paid_at
      
      t.timestamps
    end
    
    add_index :billing_cycles, [:organization_id, :year, :month], unique: true, name: 'index_billing_cycles_on_org_year_month'
    add_index :billing_cycles, [:organization_id, :status]
    add_index :billing_cycles, :start_date
  end
end
