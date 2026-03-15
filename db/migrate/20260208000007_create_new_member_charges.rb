class CreateNewMemberCharges < ActiveRecord::Migration[7.1]
  def change
    create_table :new_member_charges do |t|
      t.references :billing_cycle, null: false, foreign_key: true
      t.references :member, null: false, foreign_key: true
      t.references :organization, null: false, foreign_key: true
      
      t.string :member_name, null: false
      t.date :member_join_date, null: false
      t.decimal :charge_amount, precision: 10, scale: 2, null: false, default: 50.0
      t.datetime :charged_at
      
      t.timestamps
    end
    
    add_index :new_member_charges, [:member_id, :billing_cycle_id], unique: true, name: 'index_nmc_on_member_and_cycle'
    add_index :new_member_charges, [:organization_id, :billing_cycle_id]
    add_index :new_member_charges, :member_join_date
  end
end
