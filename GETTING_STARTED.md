# Gym SaaS - Getting Started

## Prerequisites Fixed? ✅

Your Ruby environment had issues. Here are the options:

### Option 1: Use Docker (Easiest)

1. **Start Docker Desktop** on your Mac
2. Navigate to project:
   ```bash
   cd "/Users/girishbhanarkar/Documents/New projects/gym-saas"
   ```
3. Build and start:
   ```bash
   docker-compose up --build
   ```
4. In another terminal, create database:
   ```bash
   docker-compose exec web rails db:create db:migrate
   ```
5. Visit: http://localhost:3000

### Option 2: Fix Ruby and run locally

```bash
# Install Ruby 3.3.0 with proper OpenSSL
RUBY_CONFIGURE_OPTS="--with-openssl-dir=$(brew --prefix openssl@3)" rbenv install 3.3.0

# Set as local version
cd "/Users/girishbhanarkar/Documents/New projects/gym-saas"
rbenv local 3.3.0

# Install gems
gem install bundler
bundle install

# Setup database
rails db:create db:migrate

# Start server
rails server
```

## Create First User & Organization

```bash
# In Rails console
rails console

# Create organization
org = Organization.create!(
  name: "My Gym",
  email: "gym@example.com",
  phone: "1234567890"
)

# Create admin user
user = User.create!(
  email: "admin@gym.com",
  password: "password123",
  password_confirmation: "password123",
  first_name: "Admin",
  last_name: "User",
  role: :gym_owner,
  organization: org
)
```

## Test the App

1. Visit http://localhost:3000
2. Login with: admin@gym.com / password123
3. You'll see the glassmorphic dashboard!

## What's Been Built So Far

✅ Complete database schema (11 tables)
✅ All models with business logic
✅ Billing system (₹50 per new member)
✅ Dashboard controller with analytics
✅ Members controller with CRUD
✅ Billing cycles controller
✅ Modern glassmorphic UI design system
✅ Dark mode styling
✅ Application layout with sidebar navigation

## Next: Add More Features

- Create more views (members list, billing pages)
- Add Pundit authorization
- Implement Razorpay payment gateway
- Add RSpec tests
- Deploy to production

Enjoy building! 🚀
