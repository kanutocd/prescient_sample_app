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

ActiveRecord::Schema[8.0].define(version: 2025_08_06_020428) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "chat_sessions", force: :cascade do |t|
    t.string "name"
    t.string "user_identifier", null: false
    t.datetime "started_at", null: false
    t.datetime "ended_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_chat_sessions_on_created_at"
    t.index ["started_at"], name: "index_chat_sessions_on_started_at"
    t.index ["user_identifier"], name: "index_chat_sessions_on_user_identifier"
  end

  create_table "documents", force: :cascade do |t|
    t.string "title", null: false
    t.text "content", null: false
    t.string "document_type", null: false
    t.text "embedding"
    t.json "metadata"
    t.datetime "uploaded_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_documents_on_created_at"
    t.index ["document_type"], name: "index_documents_on_document_type"
    t.index ["title"], name: "index_documents_on_title"
    t.index ["uploaded_at"], name: "index_documents_on_uploaded_at"
  end

  create_table "messages", force: :cascade do |t|
    t.bigint "chat_session_id", null: false
    t.text "content", null: false
    t.string "role", null: false
    t.string "provider_used"
    t.string "model_used"
    t.float "response_time"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["chat_session_id", "created_at"], name: "index_messages_on_chat_session_id_and_created_at"
    t.index ["chat_session_id"], name: "index_messages_on_chat_session_id"
    t.index ["created_at"], name: "index_messages_on_created_at"
    t.index ["provider_used"], name: "index_messages_on_provider_used"
    t.index ["role"], name: "index_messages_on_role"
  end

  create_table "provider_statuses", force: :cascade do |t|
    t.string "provider", null: false
    t.string "status", null: false
    t.float "response_time"
    t.text "error_message"
    t.datetime "checked_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["checked_at"], name: "index_provider_statuses_on_checked_at"
    t.index ["provider", "checked_at"], name: "index_provider_statuses_on_provider_and_checked_at"
    t.index ["status"], name: "index_provider_statuses_on_status"
  end

  add_foreign_key "messages", "chat_sessions"
end
