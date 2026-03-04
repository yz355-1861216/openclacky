class CreateSkillVersions < ActiveRecord::Migration[7.2]
  def change
    create_table :skill_versions do |t|
      t.references :skill
      t.string :version
      t.text :content
      t.string :checksum
      t.text :release_notes
      t.datetime :published_at


      t.timestamps
    end
  end
end
