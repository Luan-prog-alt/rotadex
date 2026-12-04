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

ActiveRecord::Schema[8.1].define(version: 2026_12_04_152306) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"
  enable_extension "vector"

  create_table "chats", force: :cascade do |t|
    t.string "title"
    t.bigint "trip_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["trip_id"], name: "index_chats_on_trip_id"
  end

  create_table "messages", force: :cascade do |t|
    t.string "role"
    t.text "content"
    t.bigint "chat_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.jsonb "places", default: [], null: false
    t.index ["chat_id"], name: "index_messages_on_chat_id"
  end

  create_table "saved_places", force: :cascade do |t|
    t.bigint "trip_id", null: false
    t.string "place_id", null: false
    t.string "name", null: false
    t.string "category", null: false
    t.string "address"
    t.decimal "rating", precision: 2, scale: 1
    t.integer "reviews"
    t.string "website"
    t.string "thumbnail"
    t.float "latitude"
    t.float "longitude"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.decimal "estimated_cost", precision: 12, scale: 2
    t.string "price_source"
    t.string "price_source_url"
    t.datetime "price_checked_at"
    t.jsonb "price_details", default: {}, null: false
    t.boolean "included_in_budget", default: false, null: false
    t.index ["trip_id", "place_id"], name: "index_saved_places_on_trip_id_and_place_id", unique: true
    t.index ["trip_id"], name: "index_saved_places_on_trip_id"
  end

  create_table "solid_cable_messages", force: :cascade do |t|
    t.binary "channel", null: false
    t.binary "payload", null: false
    t.datetime "created_at", null: false
    t.bigint "channel_hash", null: false
    t.index ["channel_hash"], name: "index_solid_cable_messages_on_channel_hash"
    t.index ["created_at"], name: "index_solid_cable_messages_on_created_at"
  end

  create_table "trip_memories", force: :cascade do |t|
    t.bigint "trip_id"
    t.bigint "user_id", null: false
    t.text "content"
    t.string "source"
    t.vector "embedding", limit: 1536
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["trip_id"], name: "index_trip_memories_on_trip_id"
    t.index ["user_id"], name: "index_trip_memories_on_user_id"
  end

  create_table "trips", force: :cascade do |t|
    t.string "title"
    t.string "destination"
    t.date "start_date"
    t.date "end_date"
    t.text "description"
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "travelers"
    t.decimal "budget", precision: 10, scale: 2
    t.string "currency"
    t.string "cover_image_url"
    t.index ["user_id"], name: "index_trips_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "chats", "trips"
  add_foreign_key "messages", "chats"
  add_foreign_key "saved_places", "trips"
  add_foreign_key "trip_memories", "trips"
  add_foreign_key "trip_memories", "users"
  add_foreign_key "trips", "users"
end
