require 'sidekiq/web'

Rails.application.routes.draw do
  constraints subdomain: /.*/ do
    extend Api::V1::Routes
  end

  mount Sidekiq::Web, at: '/sidekiq'
end
