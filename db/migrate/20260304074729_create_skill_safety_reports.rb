class CreateSkillSafetyReports < ActiveRecord::Migration[7.2]
  def change
    create_table :skill_safety_reports do |t|
      t.references :skill, null: false, foreign_key: true
      t.references :skill_version, null: false, foreign_key: true
      t.string :scanner, null: false
      t.string :result, null: false
      t.jsonb :raw_data
      t.datetime :scanned_at, null: false

      t.timestamps
    end

    add_index :skill_safety_reports, [:skill_id, :scanner, :scanned_at]
  end
end
