class CreateLicensePlans < ActiveRecord::Migration[7.2]
  def change
    create_table :license_plans do |t|
      t.references :user
      t.string :name
      t.string :plan_type
      t.decimal :price
      t.integer :seats, default: 1
      t.integer :validity_days
      t.jsonb :skill_ids, default: []


      t.timestamps
    end
  end
end
