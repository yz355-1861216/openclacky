class CreateDistributions < ActiveRecord::Migration[7.2]
  def change
    create_table :distributions do |t|
      t.references :user
      t.string :name
      t.string :package_name
      t.string :product_name
      t.string :logo_url
      t.string :support_contact
      t.string :update_source
      t.jsonb :config, default: {}


      t.timestamps
    end
  end
end
