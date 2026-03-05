class AddHubFieldsToSkills < ActiveRecord::Migration[7.2]
  def change
    add_column :skills, :slug, :string
    add_column :skills, :visibility, :string, default: 'private', null: false
    add_column :skills, :hub_status, :string, default: 'active', null: false
    add_column :skills, :safety_status, :string, default: 'pending', null: false
    add_column :skills, :homepage, :string
    add_column :skills, :emoji, :string
    add_column :skills, :fingerprint, :string
    add_column :skills, :download_count, :integer, default: 0, null: false
    add_column :skills, :deleted_at, :datetime

    add_index :skills, :slug, unique: true
    add_index :skills, :visibility
    add_index :skills, :hub_status
    add_index :skills, :safety_status
    add_index :skills, :deleted_at
  end
end
