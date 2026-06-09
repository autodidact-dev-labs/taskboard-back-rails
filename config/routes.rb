Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      # Auth
      post "auth/register", to: "auth#register"
      post"auth/login", to: "auth#login"

      # Recursos principales
      resources :projects do
        resources :tasks, shallow: true  # /projects/:id/tasks y /tasks/:id
      end

      # Perfil del usuario autenticado
      get"me", to: "users#me"
    end
  end
  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"
end
