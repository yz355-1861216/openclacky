class CreateSkillFiles < ActiveRecord::Migration[7.2]
  def change
    create_table :skill_files do |t|
      t.references :skill_version, null: false, foreign_key: true
      t.string :path, null: false
      t.string :content_type
      t.integer :size
      t.text :content

      t.timestamps
    end

    add_index :skill_files, [:skill_version_id, :path], unique: true
  end
end
