class CreateSkillBadges < ActiveRecord::Migration[7.2]
  def change
    create_table :skill_badges do |t|
      t.references :skill, null: false, foreign_key: true
      t.string :badge_type, null: false
      t.bigint :granted_by_id, null: false
      t.datetime :granted_at, null: false
      t.datetime :revoked_at

      t.timestamps
    end

    add_index :skill_badges, [:skill_id, :badge_type], unique: true, where: "revoked_at IS NULL"
    add_index :skill_badges, :granted_by_id
  end
end
