class CreatePayments < ActiveRecord::Migration[7.1]
  def change
    create_table :payments do |t|
      t.references :organization, null: false, foreign_key: true
      t.references :billing_cycle, foreign_key: true
      
      t.decimal :amount, precision: 10, scale: 2, null: false
      t.string :payment_type # billing, subscription, etc.
      t.integer :status, default: 0 # 0: pending, 1: completed, 2: failed, 3: refunded
      
      # Payment Gateway Details
      t.string :gateway_name # razorpay, stripe
      t.string :gateway_payment_id
      t.string :gateway_order_id
      t.jsonb :gateway_response, default: {}
      
      # Transaction Details
      t.string :payment_method # card, upi, netbanking, wallet
      t.datetime :completed_at
      t.datetime :failed_at
      t.text :failure_reason
      
      t.timestamps
    end
    
    add_index :payments, [:organization_id, :status]
    add_index :payments, :gateway_payment_id

  end
end
