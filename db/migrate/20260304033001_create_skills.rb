class CreateSkills < ActiveRecord::Migration[7.2]
  def change
    create_table :skills do |t|
      t.references :user
      t.string :name
      t.text :description
      t.string :status, default: "draft"
      t.boolean :encrypted, default: false
      t.string :version
      t.text :source_data
      t.jsonb :metadata, default: {}


      t.timestamps
    end
  end
end
