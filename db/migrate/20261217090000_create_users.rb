class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :name, null: false
      t.string :email, null: false
      t.string :encrypted_password, null: false
      t.boolean :active, null: false, default: true
      t.integer :session_version, null: false, default: 0

      t.timestamps
    end

    add_index :users, "lower(email)", unique: true
  end
end
