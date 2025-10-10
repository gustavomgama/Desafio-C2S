require "sidekiq/web"

Rails.application.routes.draw do
  mount Sidekiq::Web => "/sidekiq"

  root "emails#new"

  resources :customers, only: [ :index ]
  resources :process_logs, only: [ :index ]
  resources :emails, only: [ :new, :create ]

  get "up" => "rails/health#show", as: :rails_health_check
end
