# db/seeds.rb
puts "Seeding database..."

# Clear existing data
puts "Cleaning old data..."
Payment.destroy_all
NewMemberCharge.destroy_all
BillingCycle.destroy_all
Attendance.destroy_all
Booking.destroy_all
ClassSession.destroy_all
Subscription.destroy_all
Membership.destroy_all
Member.destroy_all
User.destroy_all
Organization.destroy_all

# Create Organization
puts "Creating Organization..."
org = Organization.create!(
  name: "FlexFlow Gym",
  email: "contact@flexflow.com",
  phone: "+91 9876543210",
  address: "123 Fitness Street, Tech Park, Bangalore",
  currency: "INR",
  timezone: "Asia/Kolkata"
)

# Create Admin User
puts "Creating Admin User..."
admin = User.create!(
  email: "admin@flexflow.com",
  password: "password123",
  password_confirmation: "password123",
  first_name: "Girish",
  last_name: "Admin",
  role: :gym_owner,
  organization: org
)

puts "Admin created: #{admin.email} / password123"

# Create Memberships
puts "Creating Membership Plans..."
plans = [
  { name: "Basic Monthly", price: 1500, duration_value: 1, duration_unit: "month", membership_type: :regular },
  { name: "Premium Quarterly", price: 4000, duration_value: 3, duration_unit: "month", membership_type: :regular },
  { name: "Platinum Yearly", price: 12000, duration_value: 1, duration_unit: "year", membership_type: :regular },
  { name: "Personal Training (10 Sessions)", price: 5000, duration_value: 2, duration_unit: "month", membership_type: :personal_training }
].map do |plan_data|
  org.memberships.create!(plan_data)
end

# Create Members & Subscriptions
puts "Creating Members..."
20.times do |i|
  join_date = Date.current - rand(0..60).days
  
  member = org.members.create!(
    first_name: Faker::Name.first_name,
    last_name: Faker::Name.last_name,
    email: Faker::Internet.email,
    phone: "+91 #{rand(7000000000..9999999999)}",
    gender: [:male, :female].sample,
    join_date: join_date,
    status: :active
  )
  
  # Assign random subscription
  plan = plans.sample
  org.subscriptions.create!(
    member: member,
    membership: plan,
    start_date: join_date,
    end_date: join_date + plan.duration_in_days.days,
    amount_paid: plan.price,
    status: :active
  )
  
  # Simulate billing charge for new members (if logic wasn't in callback/job)
  # The job CreateNewMemberChargeJob handles this potentially, but let's manually trigger for seed data if needed
  # or rely on the job if sidekiq is running. For seeding, let's just let it be or manually create charges.
end

# Create specific known member for testing
test_member = org.members.create!(
  first_name: "John",
  last_name: "Doe",
  email: "john@example.com",
  phone: "+91 9998887776",
  gender: :male,
  join_date: Date.current,
  status: :active
)

puts "Creating Classes..."
trainers = [admin] # In real app, create specific trainer users

["Yoga Flow", "HIIT Blast", "CrossFit", "Zumba"].each do |class_name|
  start_time = Time.current.beginning_of_day + rand(6..20).hours
  org.class_sessions.create!(
    name: class_name,
    start_time: start_time,
    end_time: start_time + 1.hour,
    capacity: 20,
    trainer: trainers.sample,
    status: :scheduled
  )
end

puts "Database seeded successfully!"
