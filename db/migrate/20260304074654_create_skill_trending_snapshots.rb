class CreateSkillTrendingSnapshots < ActiveRecord::Migration[7.2]
  def change
    create_table :skill_trending_snapshots do |t|
      t.references :skill, null: false, foreign_key: true
      t.float :score, null: false
      t.integer :rank, null: false
      t.datetime :computed_at, null: false

      t.timestamps
    end

    add_index :skill_trending_snapshots, [:computed_at, :rank]
  end
end
