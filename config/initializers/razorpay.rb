# config/initializers/razorpay.rb
require 'razorpay'

# Initialize Razorpay with credentials from environment variables
# For development/testing, these can be set in .env or docker-compose.yml
# Get your keys from: https://dashboard.razorpay.com/app/keys

key_id = ENV['RAZORPAY_KEY_ID'] || 'rzp_test_PLACEHOLDER'
key_secret = ENV['RAZORPAY_KEY_SECRET'] || 'secret_PLACEHOLDER'

Razorpay.setup(key_id, key_secret)

# Add a custom headers if needed (optional)
Razorpay.headers = { "Content-Type" => "application/json" }

Rails.logger.info "Razorpay initialized with Key ID: #{key_id}"
