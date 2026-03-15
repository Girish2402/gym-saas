# File: config/routes.rb
Rails.application.routes.draw do
  devise_for :users, controllers: { 
    sessions: 'users/sessions',
    registrations: 'users/registrations' 
  }
  
  # Root
  root "dashboard#index"
  
  # Dashboard
  get "dashboard", to: "dashboard#index"
  
  # Organizations (for super admin)
  resources :organizations, only: [:index, :show, :new, :create, :edit, :update]
  
  # Members
  resources :members do
    resources :subscriptions, only: [:new, :create]
    member do
      patch :activate
      patch :deactivate
      patch :freeze
      get :qr_code
    end
    collection do
      get :import
      post :process_import
    end
  end
  
  # Memberships
  resources :memberships do
    member do
      post :activate
      post :deactivate
    end
  end
  
  # Subscriptions
  resources :subscriptions, only: [:index, :show, :new, :create, :destroy]
  
  # Class Sessions
  resources :class_sessions do
    member do
      post :cancel
      get :attendance_list
    end
    resources :bookings, only: [:create, :destroy]
  end
  
  # Bookings
  resources :bookings, only: [:index] do
    member do
      post :cancel
      post :check_in
    end
  end
  
  # Attendance
  resources :attendances, only: [:index, :create] do
    collection do
      get :quick_check_in
      post :process_check_in
      get :scan_qr
    end
  end
  
  # Billing
  namespace :billing do
    resources :cycles, only: [:index, :show] do
      member do
        get :invoice
        post :generate_invoice
        post :send_payment_link
      end
    end
    resources :payments, only: [:index, :show] do
      collection do
        post :webhook # Razorpay webhook
      end
    end
  end
  
  # Analytics & Reports
  namespace :reports do
    get :overview, to: "overviews#show"
    get :members
    get :revenue
    get :attendance
    get :classes
  end
  
  # Settings
  namespace :settings do
    resource :profile, only: [:show, :update]
    resource :organization, only: [:show, :update]
    resources :users, only: [:index, :new, :create, :edit, :update, :destroy]
  end
  
  # Health check
  get "up" => "rails/health#show", as: :rails_health_check
end
