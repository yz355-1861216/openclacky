class CreateSkillReservedSlugs < ActiveRecord::Migration[7.2]
  def change
    create_table :skill_reserved_slugs do |t|
      t.string :slug, null: false
      t.references :user, foreign_key: true
      t.datetime :reserved_until, null: false

      t.timestamps
    end

    add_index :skill_reserved_slugs, :slug, unique: true
  end
end
