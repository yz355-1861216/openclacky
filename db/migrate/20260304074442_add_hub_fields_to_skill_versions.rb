class AddHubFieldsToSkillVersions < ActiveRecord::Migration[7.2]
  def change
    add_column :skill_versions, :zip_filename, :string
    add_column :skill_versions, :zip_size, :integer
    add_column :skill_versions, :file_count, :integer

  end
end
