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

ActiveRecord::Schema[7.1].define(version: 2026_02_08_000011) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "attendances", force: :cascade do |t|
    t.bigint "member_id", null: false
    t.bigint "organization_id", null: false
    t.bigint "class_session_id"
    t.datetime "check_in_time", null: false
    t.datetime "check_out_time"
    t.string "check_in_method"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["class_session_id"], name: "index_attendances_on_class_session_id"
    t.index ["member_id", "check_in_time"], name: "index_attendances_on_member_id_and_check_in_time"
    t.index ["member_id"], name: "index_attendances_on_member_id"
    t.index ["organization_id", "check_in_time"], name: "index_attendances_on_organization_id_and_check_in_time"
    t.index ["organization_id"], name: "index_attendances_on_organization_id"
  end

  create_table "billing_cycles", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.date "start_date", null: false
    t.date "end_date", null: false
    t.integer "year", null: false
    t.integer "month", null: false
    t.integer "new_member_count", default: 0
    t.decimal "charge_per_member", precision: 10, scale: 2, default: "50.0"
    t.decimal "total_amount", precision: 10, scale: 2, default: "0.0"
    t.integer "status", default: 0
    t.string "invoice_number"
    t.string "payment_gateway_id"
    t.datetime "invoiced_at"
    t.datetime "paid_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["organization_id", "status"], name: "index_billing_cycles_on_organization_id_and_status"
    t.index ["organization_id", "year", "month"], name: "index_billing_cycles_on_org_year_month", unique: true
    t.index ["organization_id"], name: "index_billing_cycles_on_organization_id"
    t.index ["start_date"], name: "index_billing_cycles_on_start_date"
  end

  create_table "bookings", force: :cascade do |t|
    t.bigint "member_id", null: false
    t.bigint "class_session_id", null: false
    t.bigint "organization_id", null: false
    t.integer "status", default: 0
    t.datetime "booked_at", null: false
    t.datetime "cancelled_at"
    t.text "cancellation_reason"
    t.boolean "checked_in", default: false
    t.datetime "checked_in_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["class_session_id", "status"], name: "index_bookings_on_class_session_id_and_status"
    t.index ["class_session_id"], name: "index_bookings_on_class_session_id"
    t.index ["member_id", "class_session_id"], name: "index_bookings_on_member_and_session", unique: true
    t.index ["member_id"], name: "index_bookings_on_member_id"
    t.index ["organization_id", "status"], name: "index_bookings_on_organization_id_and_status"
    t.index ["organization_id"], name: "index_bookings_on_organization_id"
  end

  create_table "class_sessions", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.bigint "trainer_id"
    t.string "name", null: false
    t.text "description"
    t.string "class_type"
    t.integer "capacity", default: 20
    t.integer "duration_minutes", default: 60
    t.datetime "start_time", null: false
    t.datetime "end_time", null: false
    t.boolean "recurring", default: false
    t.string "recurrence_pattern"
    t.jsonb "recurrence_days", default: []
    t.boolean "virtual", default: false
    t.string "meeting_link"
    t.integer "status", default: 0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["organization_id", "class_type"], name: "index_class_sessions_on_organization_id_and_class_type"
    t.index ["organization_id", "start_time"], name: "index_class_sessions_on_organization_id_and_start_time"
    t.index ["organization_id"], name: "index_class_sessions_on_organization_id"
    t.index ["trainer_id"], name: "index_class_sessions_on_trainer_id"
  end

  create_table "members", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.string "first_name", null: false
    t.string "last_name", null: false
    t.string "email"
    t.string "phone", null: false
    t.date "date_of_birth"
    t.integer "gender"
    t.text "address"
    t.string "photo_url"
    t.date "join_date", null: false
    t.integer "status", default: 0, null: false
    t.string "member_id"
    t.string "emergency_contact_name"
    t.string "emergency_contact_phone"
    t.string "emergency_contact_relationship"
    t.text "medical_notes"
    t.text "fitness_goals"
    t.jsonb "metadata", default: {}
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["join_date"], name: "index_members_on_join_date"
    t.index ["organization_id", "email"], name: "index_members_on_organization_id_and_email"
    t.index ["organization_id", "member_id"], name: "index_members_on_organization_id_and_member_id", unique: true
    t.index ["organization_id", "phone"], name: "index_members_on_organization_id_and_phone"
    t.index ["organization_id", "status"], name: "index_members_on_organization_id_and_status"
    t.index ["organization_id"], name: "index_members_on_organization_id"
  end

  create_table "memberships", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.string "name", null: false
    t.text "description"
    t.decimal "price", precision: 10, scale: 2, null: false
    t.integer "duration_value", null: false
    t.string "duration_unit", null: false
    t.integer "membership_type", default: 0
    t.jsonb "class_limits", default: {}
    t.time "access_start_time"
    t.time "access_end_time"
    t.boolean "weekend_access", default: true
    t.text "benefits"
    t.boolean "active", default: true
    t.integer "max_freeze_days", default: 0
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_memberships_on_name"
    t.index ["organization_id", "active"], name: "index_memberships_on_organization_id_and_active"
    t.index ["organization_id"], name: "index_memberships_on_organization_id"
  end

  create_table "new_member_charges", force: :cascade do |t|
    t.bigint "billing_cycle_id", null: false
    t.bigint "member_id", null: false
    t.bigint "organization_id", null: false
    t.string "member_name", null: false
    t.date "member_join_date", null: false
    t.decimal "charge_amount", precision: 10, scale: 2, default: "50.0", null: false
    t.datetime "charged_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["billing_cycle_id"], name: "index_new_member_charges_on_billing_cycle_id"
    t.index ["member_id", "billing_cycle_id"], name: "index_nmc_on_member_and_cycle", unique: true
    t.index ["member_id"], name: "index_new_member_charges_on_member_id"
    t.index ["member_join_date"], name: "index_new_member_charges_on_member_join_date"
    t.index ["organization_id", "billing_cycle_id"], name: "idx_on_organization_id_billing_cycle_id_e66dedb7d0"
    t.index ["organization_id"], name: "index_new_member_charges_on_organization_id"
  end

  create_table "organizations", force: :cascade do |t|
    t.string "name", null: false
    t.string "email"
    t.string "phone"
    t.text "address"
    t.string "logo_url"
    t.string "timezone", default: "Asia/Kolkata"
    t.string "currency", default: "INR"
    t.boolean "active", default: true
    t.jsonb "settings", default: {}
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_organizations_on_email"
    t.index ["name"], name: "index_organizations_on_name"
  end

  create_table "payments", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.bigint "billing_cycle_id"
    t.decimal "amount", precision: 10, scale: 2, null: false
    t.string "payment_type"
    t.integer "status", default: 0
    t.string "gateway_name"
    t.string "gateway_payment_id"
    t.string "gateway_order_id"
    t.jsonb "gateway_response", default: {}
    t.string "payment_method"
    t.datetime "completed_at"
    t.datetime "failed_at"
    t.text "failure_reason"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["billing_cycle_id"], name: "index_payments_on_billing_cycle_id"
    t.index ["gateway_payment_id"], name: "index_payments_on_gateway_payment_id"
    t.index ["organization_id", "status"], name: "index_payments_on_organization_id_and_status"
    t.index ["organization_id"], name: "index_payments_on_organization_id"
  end

  create_table "subscriptions", force: :cascade do |t|
    t.bigint "member_id", null: false
    t.bigint "membership_id", null: false
    t.bigint "organization_id", null: false
    t.date "start_date", null: false
    t.date "end_date", null: false
    t.integer "status", default: 0, null: false
    t.boolean "auto_renew", default: false
    t.decimal "amount_paid", precision: 10, scale: 2
    t.string "payment_method"
    t.date "payment_date"
    t.string "invoice_number"
    t.integer "frozen_days_used", default: 0
    t.date "freeze_start_date"
    t.date "freeze_end_date"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["end_date"], name: "index_subscriptions_on_end_date"
    t.index ["member_id", "status"], name: "index_subscriptions_on_member_id_and_status"
    t.index ["member_id"], name: "index_subscriptions_on_member_id"
    t.index ["membership_id"], name: "index_subscriptions_on_membership_id"
    t.index ["organization_id", "status"], name: "index_subscriptions_on_organization_id_and_status"
    t.index ["organization_id"], name: "index_subscriptions_on_organization_id"
    t.index ["start_date"], name: "index_subscriptions_on_start_date"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.integer "sign_in_count", default: 0, null: false
    t.datetime "current_sign_in_at"
    t.datetime "last_sign_in_at"
    t.string "current_sign_in_ip"
    t.string "last_sign_in_ip"
    t.string "first_name"
    t.string "last_name"
    t.string "phone"
    t.integer "role", default: 0, null: false
    t.bigint "organization_id"
    t.boolean "active", default: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["organization_id", "role"], name: "index_users_on_organization_id_and_role"
    t.index ["organization_id"], name: "index_users_on_organization_id"
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "attendances", "class_sessions"
  add_foreign_key "attendances", "members"
  add_foreign_key "attendances", "organizations"
  add_foreign_key "billing_cycles", "organizations"
  add_foreign_key "bookings", "class_sessions"
  add_foreign_key "bookings", "members"
  add_foreign_key "bookings", "organizations"
  add_foreign_key "class_sessions", "organizations"
  add_foreign_key "class_sessions", "users", column: "trainer_id"
  add_foreign_key "members", "organizations"
  add_foreign_key "memberships", "organizations"
  add_foreign_key "new_member_charges", "billing_cycles"
  add_foreign_key "new_member_charges", "members"
  add_foreign_key "new_member_charges", "organizations"
  add_foreign_key "payments", "billing_cycles"
  add_foreign_key "payments", "organizations"
  add_foreign_key "subscriptions", "members"
  add_foreign_key "subscriptions", "memberships"
  add_foreign_key "subscriptions", "organizations"
  add_foreign_key "users", "organizations"
end
