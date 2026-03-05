class RemoveContentFromSkillFiles < ActiveRecord::Migration[7.2]
  def change
    remove_column :skill_files, :content, :text
  end
end
