class CreateSkillAuditLogs < ActiveRecord::Migration[7.2]
  def change
    create_table :skill_audit_logs do |t|
      t.bigint :actor_id, null: false
      t.string :actor_type, null: false
      t.string :action, null: false
      t.string :target_type
      t.bigint :target_id
      t.jsonb :metadata

      t.timestamps
    end

    add_index :skill_audit_logs, [:actor_id, :actor_type]
    add_index :skill_audit_logs, [:target_id, :target_type]
    add_index :skill_audit_logs, :created_at
  end
end
