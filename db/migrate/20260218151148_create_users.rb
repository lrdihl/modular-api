class CreateUsers < ActiveRecord::Migration[8.0]
  def change
    create_table :users, id: :uuid do |t|
      t.string   :email,           null: false
      t.string   :hashed_password, null: false
      t.string   :role,            null: false, default: "customer"
      t.string   :first_name
      t.string   :last_name
      t.boolean  :active,          null: false, default: true
      t.timestamps
    end
    add_index :users, :email, unique: true

    create_table :stores, id: :uuid do |t|
      t.references :user, null: false, foreign_key: true, type: :uuid
      t.string     :name, null: false
      t.timestamps
    end

  end
end
