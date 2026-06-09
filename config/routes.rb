Rails.application.routes.draw do
  devise_for :users
  
  resources :articles do
    member do
      patch :report
    end
  end

  root "articles#index"
end