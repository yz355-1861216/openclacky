class CreateLicenses < ActiveRecord::Migration[7.2]
  def change
    create_table :licenses do |t|
      t.references :license_plan
      t.string :key
      t.string :status, default: "unused"
      t.integer :device_limit, default: 1
      t.datetime :activated_at
      t.datetime :expires_at

      t.index :key

      t.timestamps
    end
  end
end
