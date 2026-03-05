# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[7.2].define(version: 2026_03_05_060626) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "activated_devices", force: :cascade do |t|
    t.bigint "license_id"
    t.string "device_id"
    t.jsonb "device_info", default: {}
    t.datetime "activated_at"
    t.datetime "last_seen_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["device_id"], name: "index_activated_devices_on_device_id"
    t.index ["license_id"], name: "index_activated_devices_on_license_id"
  end

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "admin_oplogs", force: :cascade do |t|
    t.bigint "administrator_id", null: false
    t.string "action"
    t.string "resource_type"
    t.integer "resource_id"
    t.string "ip_address"
    t.text "user_agent"
    t.text "details"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["action"], name: "index_admin_oplogs_on_action"
    t.index ["administrator_id"], name: "index_admin_oplogs_on_administrator_id"
    t.index ["created_at"], name: "index_admin_oplogs_on_created_at"
    t.index ["resource_type", "resource_id"], name: "index_admin_oplogs_on_resource_type_and_resource_id"
  end

  create_table "administrators", force: :cascade do |t|
    t.string "name", null: false
    t.string "password_digest"
    t.string "role", null: false
    t.boolean "first_login", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_administrators_on_name", unique: true
    t.index ["role"], name: "index_administrators_on_role"
  end

  create_table "distributions", force: :cascade do |t|
    t.bigint "user_id"
    t.string "name"
    t.string "package_name"
    t.string "product_name"
    t.string "logo_url"
    t.string "support_contact"
    t.string "update_source"
    t.jsonb "config", default: {}
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_distributions_on_user_id"
  end

  create_table "friendly_id_slugs", force: :cascade do |t|
    t.string "slug", null: false
    t.integer "sluggable_id", null: false
    t.string "sluggable_type", limit: 50
    t.string "scope"
    t.datetime "created_at"
    t.index ["slug", "sluggable_type", "scope"], name: "index_friendly_id_slugs_on_slug_and_sluggable_type_and_scope", unique: true
    t.index ["slug", "sluggable_type"], name: "index_friendly_id_slugs_on_slug_and_sluggable_type"
    t.index ["sluggable_type", "sluggable_id"], name: "index_friendly_id_slugs_on_sluggable_type_and_sluggable_id"
  end

  create_table "good_job_batches", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.text "description"
    t.jsonb "serialized_properties"
    t.text "on_finish"
    t.text "on_success"
    t.text "on_discard"
    t.text "callback_queue_name"
    t.integer "callback_priority"
    t.datetime "enqueued_at"
    t.datetime "discarded_at"
    t.datetime "finished_at"
    t.datetime "jobs_finished_at"
  end

  create_table "good_job_executions", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.uuid "active_job_id", null: false
    t.text "job_class"
    t.text "queue_name"
    t.jsonb "serialized_params"
    t.datetime "scheduled_at"
    t.datetime "finished_at"
    t.text "error"
    t.integer "error_event", limit: 2
    t.text "error_backtrace", array: true
    t.uuid "process_id"
    t.interval "duration"
    t.index ["active_job_id", "created_at"], name: "index_good_job_executions_on_active_job_id_and_created_at"
    t.index ["process_id", "created_at"], name: "index_good_job_executions_on_process_id_and_created_at"
  end

  create_table "good_job_processes", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.jsonb "state"
    t.integer "lock_type", limit: 2
  end

  create_table "good_job_settings", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.text "key"
    t.jsonb "value"
    t.index ["key"], name: "index_good_job_settings_on_key", unique: true
  end

  create_table "good_jobs", id: :uuid, default: -> { "gen_random_uuid()" }, force: :cascade do |t|
    t.text "queue_name"
    t.integer "priority"
    t.jsonb "serialized_params"
    t.datetime "scheduled_at"
    t.datetime "performed_at"
    t.datetime "finished_at"
    t.text "error"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.uuid "active_job_id"
    t.text "concurrency_key"
    t.text "cron_key"
    t.uuid "retried_good_job_id"
    t.datetime "cron_at"
    t.uuid "batch_id"
    t.uuid "batch_callback_id"
    t.boolean "is_discrete"
    t.integer "executions_count"
    t.text "job_class"
    t.integer "error_event", limit: 2
    t.text "labels", array: true
    t.uuid "locked_by_id"
    t.datetime "locked_at"
    t.index ["active_job_id", "created_at"], name: "index_good_jobs_on_active_job_id_and_created_at"
    t.index ["batch_callback_id"], name: "index_good_jobs_on_batch_callback_id", where: "(batch_callback_id IS NOT NULL)"
    t.index ["batch_id"], name: "index_good_jobs_on_batch_id", where: "(batch_id IS NOT NULL)"
    t.index ["concurrency_key", "created_at"], name: "index_good_jobs_on_concurrency_key_and_created_at"
    t.index ["concurrency_key"], name: "index_good_jobs_on_concurrency_key_when_unfinished", where: "(finished_at IS NULL)"
    t.index ["cron_key", "created_at"], name: "index_good_jobs_on_cron_key_and_created_at_cond", where: "(cron_key IS NOT NULL)"
    t.index ["cron_key", "cron_at"], name: "index_good_jobs_on_cron_key_and_cron_at_cond", unique: true, where: "(cron_key IS NOT NULL)"
    t.index ["finished_at"], name: "index_good_jobs_jobs_on_finished_at", where: "((retried_good_job_id IS NULL) AND (finished_at IS NOT NULL))"
    t.index ["labels"], name: "index_good_jobs_on_labels", where: "(labels IS NOT NULL)", using: :gin
    t.index ["locked_by_id"], name: "index_good_jobs_on_locked_by_id", where: "(locked_by_id IS NOT NULL)"
    t.index ["priority", "created_at"], name: "index_good_job_jobs_for_candidate_lookup", where: "(finished_at IS NULL)"
    t.index ["priority", "created_at"], name: "index_good_jobs_jobs_on_priority_created_at_when_unfinished", order: { priority: "DESC NULLS LAST" }, where: "(finished_at IS NULL)"
    t.index ["priority", "scheduled_at"], name: "index_good_jobs_on_priority_scheduled_at_unfinished_unlocked", where: "((finished_at IS NULL) AND (locked_by_id IS NULL))"
    t.index ["queue_name", "scheduled_at"], name: "index_good_jobs_on_queue_name_and_scheduled_at", where: "(finished_at IS NULL)"
    t.index ["scheduled_at"], name: "index_good_jobs_on_scheduled_at", where: "(finished_at IS NULL)"
  end

  create_table "license_plans", force: :cascade do |t|
    t.bigint "user_id"
    t.string "name"
    t.string "plan_type"
    t.decimal "price"
    t.integer "seats", default: 1
    t.integer "validity_days"
    t.jsonb "skill_ids", default: []
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_license_plans_on_user_id"
  end

  create_table "licenses", force: :cascade do |t|
    t.bigint "license_plan_id"
    t.string "key"
    t.string "status", default: "unused"
    t.integer "device_limit", default: 1
    t.datetime "activated_at"
    t.datetime "expires_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["key"], name: "index_licenses_on_key"
    t.index ["license_plan_id"], name: "index_licenses_on_license_plan_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "user_agent"
    t.string "ip_address"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "skill_audit_logs", force: :cascade do |t|
    t.bigint "actor_id", null: false
    t.string "actor_type", null: false
    t.string "action", null: false
    t.string "target_type"
    t.bigint "target_id"
    t.jsonb "metadata"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["actor_id", "actor_type"], name: "index_skill_audit_logs_on_actor_id_and_actor_type"
    t.index ["created_at"], name: "index_skill_audit_logs_on_created_at"
    t.index ["target_id", "target_type"], name: "index_skill_audit_logs_on_target_id_and_target_type"
  end

  create_table "skill_badges", force: :cascade do |t|
    t.bigint "skill_id", null: false
    t.string "badge_type", null: false
    t.bigint "granted_by_id", null: false
    t.datetime "granted_at", null: false
    t.datetime "revoked_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["granted_by_id"], name: "index_skill_badges_on_granted_by_id"
    t.index ["skill_id", "badge_type"], name: "index_skill_badges_on_skill_id_and_badge_type", unique: true, where: "(revoked_at IS NULL)"
    t.index ["skill_id"], name: "index_skill_badges_on_skill_id"
  end

  create_table "skill_daily_stats", force: :cascade do |t|
    t.bigint "skill_id", null: false
    t.date "date", null: false
    t.integer "download_count", default: 0, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["skill_id", "date"], name: "index_skill_daily_stats_on_skill_id_and_date", unique: true
    t.index ["skill_id"], name: "index_skill_daily_stats_on_skill_id"
  end

  create_table "skill_download_events", force: :cascade do |t|
    t.bigint "skill_id", null: false
    t.bigint "skill_version_id", null: false
    t.bigint "user_id"
    t.string "ip_address"
    t.datetime "downloaded_at", null: false
    t.boolean "processed", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["processed"], name: "index_skill_download_events_on_processed"
    t.index ["skill_id", "ip_address", "downloaded_at"], name: "idx_on_skill_id_ip_address_downloaded_at_9033e1b654"
    t.index ["skill_id", "user_id", "downloaded_at"], name: "idx_on_skill_id_user_id_downloaded_at_6ba2b8d2f9"
    t.index ["skill_id"], name: "index_skill_download_events_on_skill_id"
    t.index ["skill_version_id"], name: "index_skill_download_events_on_skill_version_id"
    t.index ["user_id"], name: "index_skill_download_events_on_user_id"
  end

  create_table "skill_files", force: :cascade do |t|
    t.bigint "skill_version_id", null: false
    t.string "path", null: false
    t.string "content_type"
    t.integer "size"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.text "content"
    t.index ["skill_version_id", "path"], name: "index_skill_files_on_skill_version_id_and_path", unique: true
    t.index ["skill_version_id"], name: "index_skill_files_on_skill_version_id"
  end

  create_table "skill_reserved_slugs", force: :cascade do |t|
    t.string "slug", null: false
    t.bigint "user_id"
    t.datetime "reserved_until", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["slug"], name: "index_skill_reserved_slugs_on_slug", unique: true
    t.index ["user_id"], name: "index_skill_reserved_slugs_on_user_id"
  end

  create_table "skill_safety_reports", force: :cascade do |t|
    t.bigint "skill_id", null: false
    t.bigint "skill_version_id", null: false
    t.string "scanner", null: false
    t.string "result", null: false
    t.jsonb "raw_data"
    t.datetime "scanned_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["skill_id", "scanner", "scanned_at"], name: "idx_on_skill_id_scanner_scanned_at_3e942d4ba1"
    t.index ["skill_id"], name: "index_skill_safety_reports_on_skill_id"
    t.index ["skill_version_id"], name: "index_skill_safety_reports_on_skill_version_id"
  end

  create_table "skill_trending_snapshots", force: :cascade do |t|
    t.bigint "skill_id", null: false
    t.float "score", null: false
    t.integer "rank", null: false
    t.datetime "computed_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["computed_at", "rank"], name: "index_skill_trending_snapshots_on_computed_at_and_rank"
    t.index ["skill_id"], name: "index_skill_trending_snapshots_on_skill_id"
  end

  create_table "skill_version_tags", force: :cascade do |t|
    t.bigint "skill_id", null: false
    t.bigint "skill_version_id", null: false
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["skill_id", "name"], name: "index_skill_version_tags_on_skill_id_and_name", unique: true
    t.index ["skill_id"], name: "index_skill_version_tags_on_skill_id"
    t.index ["skill_version_id"], name: "index_skill_version_tags_on_skill_version_id"
  end

  create_table "skill_versions", force: :cascade do |t|
    t.bigint "skill_id"
    t.string "version"
    t.text "content"
    t.string "checksum"
    t.text "release_notes"
    t.datetime "published_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "zip_filename"
    t.integer "zip_size"
    t.integer "file_count"
    t.index ["skill_id"], name: "index_skill_versions_on_skill_id"
  end

  create_table "skills", force: :cascade do |t|
    t.bigint "user_id"
    t.string "name"
    t.text "description"
    t.string "status", default: "draft"
    t.boolean "encrypted", default: false
    t.string "version"
    t.text "source_data"
    t.jsonb "metadata", default: {}
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "slug"
    t.string "visibility", default: "private", null: false
    t.string "hub_status", default: "active", null: false
    t.string "safety_status", default: "pending", null: false
    t.string "homepage"
    t.string "emoji"
    t.string "fingerprint"
    t.integer "download_count", default: 0, null: false
    t.datetime "deleted_at"
    t.tsvector "search_vector"
    t.index ["deleted_at"], name: "index_skills_on_deleted_at"
    t.index ["hub_status"], name: "index_skills_on_hub_status"
    t.index ["safety_status"], name: "index_skills_on_safety_status"
    t.index ["search_vector"], name: "index_skills_on_search_vector", using: :gin
    t.index ["slug"], name: "index_skills_on_slug", unique: true
    t.index ["user_id"], name: "index_skills_on_user_id"
    t.index ["visibility"], name: "index_skills_on_visibility"
  end

  create_table "users", force: :cascade do |t|
    t.string "name"
    t.string "email", null: false
    t.string "password_digest"
    t.boolean "verified", default: false, null: false
    t.string "provider"
    t.string "uid"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "role", default: "user", null: false
    t.datetime "banned_at"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["role"], name: "index_users_on_role"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "admin_oplogs", "administrators"
  add_foreign_key "sessions", "users"
  add_foreign_key "skill_badges", "skills"
  add_foreign_key "skill_daily_stats", "skills"
  add_foreign_key "skill_download_events", "skill_versions"
  add_foreign_key "skill_download_events", "skills"
  add_foreign_key "skill_download_events", "users"
  add_foreign_key "skill_files", "skill_versions"
  add_foreign_key "skill_reserved_slugs", "users"
  add_foreign_key "skill_safety_reports", "skill_versions"
  add_foreign_key "skill_safety_reports", "skills"
  add_foreign_key "skill_trending_snapshots", "skills"
  add_foreign_key "skill_version_tags", "skill_versions"
  add_foreign_key "skill_version_tags", "skills"
end
