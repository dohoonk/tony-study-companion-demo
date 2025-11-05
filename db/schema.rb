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

ActiveRecord::Schema[8.0].define(version: 2025_11_04_164707) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"
  enable_extension "vector"

  create_table "companion_memories", force: :cascade do |t|
    t.bigint "session_id", null: false
    t.string "topic"
    t.text "skills_covered"
    t.text "misconceptions"
    t.text "context_text"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["session_id"], name: "index_companion_memories_on_session_id"
  end

  create_table "embeddings", force: :cascade do |t|
    t.bigint "companion_memory_id", null: false
    t.vector "embedding", limit: 1536
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["companion_memory_id"], name: "index_embeddings_on_companion_memory_id"
  end

  create_table "goal_skills", force: :cascade do |t|
    t.bigint "goal_id", null: false
    t.bigint "skill_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["goal_id"], name: "index_goal_skills_on_goal_id"
    t.index ["skill_id"], name: "index_goal_skills_on_skill_id"
  end

  create_table "goals", force: :cascade do |t|
    t.bigint "student_id", null: false
    t.string "name"
    t.integer "progress_pct", default: 0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["student_id"], name: "index_goals_on_student_id"
  end

  create_table "next_goal_rules", force: :cascade do |t|
    t.bigint "from_goal_id", null: false
    t.bigint "to_goal_id", null: false
    t.integer "priority"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["from_goal_id", "priority"], name: "index_next_goal_rules_on_from_goal_id_and_priority"
    t.index ["from_goal_id"], name: "index_next_goal_rules_on_from_goal_id"
    t.index ["to_goal_id"], name: "index_next_goal_rules_on_to_goal_id"
  end

  create_table "practice_attempts", force: :cascade do |t|
    t.bigint "student_id", null: false
    t.bigint "practice_item_id", null: false
    t.boolean "correct"
    t.text "student_answer"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["created_at"], name: "index_practice_attempts_on_created_at"
    t.index ["practice_item_id"], name: "index_practice_attempts_on_practice_item_id"
    t.index ["student_id", "created_at"], name: "index_practice_attempts_on_student_id_and_created_at"
    t.index ["student_id", "practice_item_id"], name: "index_practice_attempts_on_student_id_and_practice_item_id"
    t.index ["student_id"], name: "index_practice_attempts_on_student_id"
  end

  create_table "practice_items", force: :cascade do |t|
    t.bigint "skill_id", null: false
    t.integer "difficulty", default: 0
    t.text "prompt"
    t.text "answer"
    t.text "hint"
    t.text "explanation"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["skill_id", "difficulty"], name: "index_practice_items_on_skill_id_and_difficulty"
    t.index ["skill_id"], name: "index_practice_items_on_skill_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.bigint "student_id", null: false
    t.integer "status", default: 0
    t.datetime "completed_at"
    t.string "subject"
    t.integer "duration_minutes"
    t.text "transcript"
    t.datetime "occurred_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["occurred_at"], name: "index_sessions_on_occurred_at"
    t.index ["status"], name: "index_sessions_on_status"
    t.index ["student_id"], name: "index_sessions_on_student_id"
  end

  create_table "skills", force: :cascade do |t|
    t.string "name"
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "students", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "name"
    t.integer "grade"
    t.string "school"
    t.jsonb "preferences"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_students_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email"
    t.string "password_digest"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  add_foreign_key "companion_memories", "sessions"
  add_foreign_key "embeddings", "companion_memories"
  add_foreign_key "goal_skills", "goals"
  add_foreign_key "goal_skills", "skills"
  add_foreign_key "goals", "students"
  add_foreign_key "next_goal_rules", "goals", column: "from_goal_id"
  add_foreign_key "next_goal_rules", "goals", column: "to_goal_id"
  add_foreign_key "practice_attempts", "practice_items"
  add_foreign_key "practice_attempts", "students"
  add_foreign_key "practice_items", "skills"
  add_foreign_key "sessions", "students"
  add_foreign_key "students", "users"
end
