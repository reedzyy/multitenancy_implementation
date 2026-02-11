Dir.glob(Rails.root.join('app/middlewares/*').to_s).each do |file|
  require_relative file if file.end_with? '_middleware.rb'
end

Rails.application.config.middleware.use ::TenantMiddleware
