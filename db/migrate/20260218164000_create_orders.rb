class CreateOrders < ActiveRecord::Migration[8.0]
  def change
    create_table :orders, id: :uuid do |t|
      t.uuid    :customer_id, null: false   # referência a users.id
      t.uuid    :store_id,    null: false   # referência a stores.id
      t.string  :status,      null: false, default: "pending"
      t.decimal :total_cents, null: false, precision: 12, scale: 2
      t.jsonb   :metadata,    null: false, default: {}
      t.timestamps
    end
    add_index :orders, :customer_id
    add_index :orders, :store_id
    add_index :orders, :status
    
    create_table :order_items, id: :uuid do |t|
      t.references :order, null: false, foreign_key: true, type: :uuid
      t.string  :product_id,   null: false
      t.string  :product_name, null: false
      t.integer :quantity,     null: false
      t.decimal :unit_price,   null: false, precision: 12, scale: 2
      t.timestamps
    end
  end
end
