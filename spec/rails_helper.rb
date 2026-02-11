# frozen_string_literal: true

require 'spec_helper'
ENV['RAILS_ENV'] ||= 'test'
require_relative '../config/environment'
require_relative './support/factory_bot'

# Prevent database truncation if the environment is production
abort('The Rails environment is running in production mode!') if Rails.env.production?
require 'rspec/rails'

Dir[Rails.root.join('spec/support/**/*.rb')].each { |f| require f }

begin
  ActiveRecord::Migration.maintain_test_schema!
rescue ActiveRecord::PendingMigrationError => e
  abort e.to_s.strip
end

RSpec.configure do |config|
  config.use_transactional_fixtures = true
  config.infer_spec_type_from_file_location!
  config.filter_rails_from_backtrace!

  config.before do
    ActiveRecord::Base.establish_connection(:output)
    Apartment::Tenant.switch('public') do
      tenant = Tenant.create!(domain: 'test.domain.com', slug: 'test-domain-com')
      User.create!(key: 'KEY', tenant:)
    end

    Current.tenant = Tenant.find_by(slug: 'test-domain-com')
    Current.user = User.find_by(key: 'KEY')
  end

  config.after do
    Current.tenant = nil
    Current.user = nil
  end
end
