Rails.application.routes.draw do
  # Devise routes with custom controllers
  devise_for :users, path: '', path_names: {
    sign_in: 'login',
    sign_out: 'logout',
    registration: 'signup'
  },
  controllers: {
    sessions: 'users/sessions',
    registrations: 'users/registrations'
  }

  # API routes
  namespace :api do
    namespace :v1 do
      # User routes
      get 'me', to: 'users#me'
      resources :users, only: [:show]

      # Neighborhood routes
      resources :neighborhoods, only: [:index, :show] do
        member do
          post 'recompute'
        end
      end

      # Leaderboard routes
      get 'leaderboards/global', to: 'leaderboards#global'

      # Badge routes
      get 'badges/mine', to: 'badges#mine'
      resources :badges, only: [:index]
    end
  end

  # Health check
  get "up" => "rails/health#show", as: :rails_health_check
end
