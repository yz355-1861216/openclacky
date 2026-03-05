class CreateSkillDownloadEvents < ActiveRecord::Migration[7.2]
  def change
    create_table :skill_download_events do |t|
      t.references :skill, null: false, foreign_key: true
      t.references :skill_version, null: false, foreign_key: true
      t.references :user, foreign_key: true
      t.string :ip_address
      t.datetime :downloaded_at, null: false
      t.boolean :processed, default: false, null: false

      t.timestamps
    end

    add_index :skill_download_events, [:skill_id, :user_id, :downloaded_at]
    add_index :skill_download_events, [:skill_id, :ip_address, :downloaded_at]
    add_index :skill_download_events, :processed
  end
end
