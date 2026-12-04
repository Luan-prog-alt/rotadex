Rails.application.routes.draw do
  devise_for :users

  root to: "pages#home"

  resource :discovery, only: %i[create destroy], controller: "discovery" do
    post :explore
  end

  resources :trips, only: %i[index show new create destroy] do
    resources :chats, only: [:create]
    resources :saved_places, only: %i[index create update destroy]
  end

  resources :chats, only: [:show] do
    resources :messages, only: [:create]
  end
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  # root "posts#index"
end
