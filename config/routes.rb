Rails.application.routes.draw do
  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Authentication
  get "login", to: "sessions#new", as: :login
  post "login", to: "sessions#create"
  delete "logout", to: "sessions#destroy", as: :logout

  # API routes
  namespace :api do
    namespace :companion do
      post "chat", to: "chat#create"
      get "progress", to: "progress#show"
      get "nudge", to: "nudge#show"
    end

    post "practice/start", to: "practice#start"
    post "practice/submit", to: "practice#submit"

    resources :sessions, only: [:create] do
      member do
        post :summarize
      end
    end
  end

  # Dashboard (for React frontend)
  root "dashboard#show"
  get "dashboard", to: "dashboard#show"

  # Demo/Testing page
  get "demo", to: "demo#show"
  post "demo/setup_goal_completion", to: "demo#setup_goal_completion"
  post "demo/setup_retention_nudge", to: "demo#setup_retention_nudge"
  post "demo/setup_multi_goal", to: "demo#setup_multi_goal"
  post "demo/setup_complete_demo", to: "demo#setup_complete_demo"
  post "demo/reset_all", to: "demo#reset_all"
  post "demo/complete_goal", to: "demo#complete_goal"
end
