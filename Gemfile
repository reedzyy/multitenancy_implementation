source 'https://rubygems.org'

ruby '3.2.2'

gem 'bootsnap', require: false
gem 'pg', '~> 1.5'
gem 'puma', '>= 5.0'
gem 'rack-cors'
gem 'rails', '~> 7.0.4'

gem 'redis', '~> 5.0'
gem 'sidekiq'

# Multi tenant support
gem 'ros-apartment', require: 'apartment', github: 'rails-on-services/apartment', branch: 'development'

gem 'alba'
gem 'oj'

group :development, :test do
  gem 'factory_bot_rails', '~> 6.2'
  gem 'faker'
  gem 'rspec-rails', '~> 6.0'
end
