source "https://rubygems.org"

ruby "3.2.8"

# Bundle edge Rails instead: gem "rails", github: "rails/rails", branch: "main"
gem "rails", "~> 7.1.5"
gem "sprockets-rails"

# Use postgresql as the database for Active Record
gem "pg", "~> 1.1"

# Use the Puma web server
gem "puma", ">= 5.0"

# Use JavaScript with ESM import maps
gem "importmap-rails"

# Hotwire's SPA-like page accelerator
gem "turbo-rails"

# Hotwire's modest JavaScript framework
gem "stimulus-rails"

# Use Tailwind CSS
gem "tailwindcss-rails"

# Build JSON APIs with ease
gem "jbuilder"
gem "kaminari"

# Authentication
gem "devise", "~> 4.9"

# Authorization
gem "pundit", "~> 2.3"

# Use Active Model has_secure_password
gem "bcrypt", "~> 3.1.22"

# Reduces boot times through caching
gem "bootsnap", require: false

# Sidekiq for background jobs
gem "sidekiq", "~> 7.0"

# Redis for caching and Sidekiq
gem "redis", "~> 5.0"

# Image processing
gem "image_processing", "~> 1.2"

# PDF generation
gem "prawn", "~> 2.4"
gem "prawn-table", "~> 0.2"

# Excel export
gem "caxlsx", "~> 3.4"
gem "caxlsx_rails", "~> 0.6"

# QR code generation
gem "rqrcode", "~> 2.0"

# Payment processing (Razorpay)
gem "razorpay", "~> 3.0"

# Environment variables
gem "dotenv-rails", "~> 2.8", groups: [:development, :test]

group :development, :test do
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"
  gem "rspec-rails", "~> 6.0"
  gem "factory_bot_rails", "~> 6.2"
  gem "faker", "~> 3.2"
end

group :development do
  gem "web-console"
  gem "annotate", "~> 3.2"
end
