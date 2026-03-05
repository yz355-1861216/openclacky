class CreateSkillDailyStats < ActiveRecord::Migration[7.2]
  def change
    create_table :skill_daily_stats do |t|
      t.references :skill, null: false, foreign_key: true
      t.date :date, null: false
      t.integer :download_count, default: 0, null: false

      t.timestamps
    end

    add_index :skill_daily_stats, [:skill_id, :date], unique: true
  end
end
