Rails.application.routes.draw do
  devise_for :users

  root to: "pages#home"

  resource :discovery, only: %i[create destroy], controller: "discovery" do
    post :explore
  end

  resources :trips, only: %i[index show new create destroy] do
    resources :chats, only: [:create]
    resources :saved_places, only: %i[index create update destroy]
    resources :flights, only: %i[index create]
  end

  resources :chats, only: [:show] do
    resources :messages, only: [:create]
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
