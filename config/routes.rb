Rails.application.routes.draw do
  root "emails#new"

  resources :customers, only: [ :index ]
  resources :process_logs, only: [ :index ]
  resources :emails, only: [ :new, :create ]

  get "up" => "rails/health#show", as: :rails_health_check
end
