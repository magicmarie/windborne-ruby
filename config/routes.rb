Rails.application.routes.draw do
  get "balloons/index"
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Return all balloon positions (no weather)
  get "/balloons", to: "balloons#index"

  # Return weather for a single balloon
  get "/balloons/weather", to: "balloons#weather"
end
