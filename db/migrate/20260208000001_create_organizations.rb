class CreateOrganizations < ActiveRecord::Migration[7.1]
  def change
    create_table :organizations do |t|
      t.string :name, null: false
      t.string :email
      t.string :phone
      t.text :address
      t.string :logo_url
      t.string :timezone, default: 'Asia/Kolkata'
      t.string :currency, default: 'INR'
      t.boolean :active, default: true
      t.jsonb :settings, default: {}
      
      t.timestamps
    end
    
    add_index :organizations, :name
    add_index :organizations, :email
  end
end
