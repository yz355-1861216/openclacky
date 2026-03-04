class CreateActivatedDevices < ActiveRecord::Migration[7.2]
  def change
    create_table :activated_devices do |t|
      t.references :license
      t.string :device_id
      t.jsonb :device_info, default: {}
      t.datetime :activated_at
      t.datetime :last_seen_at

      t.index :device_id

      t.timestamps
    end
  end
end
