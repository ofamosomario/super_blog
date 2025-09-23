# frozen_string_literal: true

Rails.application.routes.draw do
  mount Rswag::Ui::Engine => "/api-docs"
  mount Rswag::Api::Engine => "/api-docs"

  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api do
    namespace :v1 do
      resource :users, only: [] do
        resource :sessions, controller: "users/sessions"
        resources :passwords, controller: "users/passwords"
      end

      resource :posts, only: [] do
        resources :ip_users, only: :index, controller: "posts/ip_users"
      end

      resources :users, only: [ :create, :show, :update ]
      resources :posts, only: [ :index, :create ] do
        resources :rates, only: :create, controller: "posts/rates"
      end
    end
  end
end
