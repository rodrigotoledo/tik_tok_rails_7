# config/routes.rb
Rails.application.routes.draw do
  root "videos#feed"

  # Autenticação
  get "login", to: "sessions#new"
  post "login", to: "sessions#create"
  delete "logout", to: "sessions#destroy"

  get "signup", to: "users#new"
  post "signup", to: "users#create"

  # Videos
  resources :videos do
    member do
      post :like
      post :comment
    end

    collection do
      get :feed
      get :trending
      get :search
    end
  end

  # Users
  get "@:username", to: "users#show", as: :user
  post "@:username/follow", to: "users#follow", as: :follow_user
  delete "@:username/unfollow", to: "users#unfollow", as: :unfollow_user

  # Hashtags
  resources :hashtags, only: [:show]

  # API (opcional)
  namespace :api do
    namespace :v1 do
      resources :videos, only: [:index, :show]
      resources :users, only: [:show]
    end
  end
end
