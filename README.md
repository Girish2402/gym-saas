# Gym Management SaaS

A comprehensive gym management system with a unique **pay-per-new-member** pricing model (₹50 per new member only).

## 🚀 Quick Start

### Prerequisites
- Docker & Docker Compose
- OR Ruby 3.3.0 + PostgreSQL 15

### Option 1: Docker (Recommended)

```bash
cd gym-saas

# Start services
docker-compose up -d

# Create database
docker-compose exec web rails db:create db:migrate

# Seed data (optional)
docker-compose exec web rails db:seed

# Open browser
open http://localhost:3000
```

### Option 2: Local Development

```bash
# Install Ruby 3.3.0
rbenv install 3.3.0
rbenv local 3.3.0

# Install dependencies
bundle install

# Setup database
rails db:create db:migrate

# Start server
rails server
```

---

## 💡 Unique Pricing Model

**Pay ONLY for new members - ₹50 per new member, one-time**

- Month 1: 10 new members join → Bill = ₹500
- Month 2: 5 new members join → Bill = ₹250
- Month 3: 0 new members → Bill = ₹0

Existing members are **never charged again**.

---

## 📊 Features

### Core Functionality
- ✅ Multi-tenant organization management
- ✅ Member profiles with QR codes
- ✅ Membership plans & subscriptions
- ✅ Class scheduling & bookings
- ✅ Attendance tracking
- ✅ Automated monthly billing
- ✅ Razorpay payment integration
- ✅ Invoice generation

### Billing System
- ✅ Automatic billing on last day of month
- ✅ One-time ₹50 charge per new member
- ✅ Invoice generation with PDF export
- ✅ Payment tracking & webhooks
- ✅ Email notifications

---

## 🏗️ Architecture

**Tech Stack:**
- Rails 7.2.3
- PostgreSQL 15
- Tailwind CSS 4.0
- Hotwire (Turbo + Stimulus)
- Sidekiq for background jobs
- Razorpay for payments

**Database:** 11 tables with comprehensive indexes
**Models:** 11 ActiveRecord models with business logic
**Services:** Billing processor, Payment service
**Jobs:** Monthly billing automation

---

## 📁 Project Structure

```
app/
├── models/          # 11 models (Organization, User, Member, etc.)
├── services/        # Billing::CycleProcessor, PaymentService
├── jobs/            # MonthlyBillingJob, CreateNewMemberChargeJob
├── controllers/     # (To be implemented)
└── views/           # (To be implemented)

db/migrate/          # 11 migrations
config/routes.rb     # Complete routing structure
```

---

## 🔧 Development

### Run Tests
```bash
docker-compose exec web rspec
```

### Access Rails Console
```bash
docker-compose exec web rails console
```

### View Logs
```bash
docker-compose logs -f web
```

### Stop Services
```bash
docker-compose down
```

---

## 📋 Next Steps

1. **Controllers & Views** - Implement UI for all features
2. **Dashboard** - Analytics with charts
3. **Modern UI** - Glassmorphism, dark mode, animations
4. **Pundit Policies** - Authorization rules
5. **Testing** - RSpec test suite
6. **Deployment** - Heroku/Render setup

---

## 📚 Documentation

See [walkthrough.md](file:///Users/girishbhanarkar/.gemini/antigravity/brain/4f6d575e-61fd-4a4a-b879-b850914d1183/walkthrough.md) for detailed implementation guide.

See [implementation_plan.md](file:///Users/girishbhanarkar/.gemini/antigravity/brain/4f6d575e-61fd-4a4a-b879-b850914d1183/implementation_plan.md) for complete technical specifications.

---

## 🤝 Support

For questions or issues, contact the development team.

---

## 📄 License

Proprietary - All rights reserved
