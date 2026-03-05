class AddHubFieldsToUsers < ActiveRecord::Migration[7.2]
  def change
    add_column :users, :role, :string, default: 'user', null: false
    add_column :users, :banned_at, :datetime

    add_index :users, :role
  end
end
