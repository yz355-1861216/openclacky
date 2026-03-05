class CreateSkillVersionTags < ActiveRecord::Migration[7.2]
  def change
    create_table :skill_version_tags do |t|
      t.references :skill, null: false, foreign_key: true
      t.references :skill_version, null: false, foreign_key: true
      t.string :name, null: false

      t.timestamps
    end

    add_index :skill_version_tags, [:skill_id, :name], unique: true
  end
end
