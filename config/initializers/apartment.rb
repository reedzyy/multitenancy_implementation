Apartment.configure do |config|
  config.tenant_names = -> { Tenant.all.map(&:slug).flatten }
  config.use_schemas = true
  config.prepend_environment = Rails.env.development? || Rails.env.test?
  config.excluded_models = %w[User Tenant]
  config.active_record_log = true
end
