class CreatePayments < ActiveRecord::Migration[8.0]
  def change
    create_table :payments, id: :uuid do |t|
      t.uuid    :order_id,   null: false
      t.string  :status,     null: false, default: "pending"
      t.decimal :amount,     null: false, precision: 12, scale: 2
      t.string  :gateway_id                # id externo do gateway (simulado)
      t.jsonb   :metadata,   null: false, default: {}
      t.timestamps
    end

    add_index :payments, :order_id
    add_index :payments, :status
  end
end