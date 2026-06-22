require "sidekiq/web"

Rails.application.routes.draw do
  root "feed#index"
  post "refresh", to: "feed#refresh"

  # Painel do Sidekiq (em produção, proteja com autenticação).
  mount Sidekiq::Web => "/sidekiq"

  get "up" => "rails/health#show", as: :rails_health_check
end
