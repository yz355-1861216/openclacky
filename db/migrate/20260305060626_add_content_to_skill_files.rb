class AddContentToSkillFiles < ActiveRecord::Migration[7.2]
  def change
    add_column :skill_files, :content, :text

  end
end
