module Tenants
  class CreateTenantJob < BaseJob
    sidekiq_options queue: 'operations', tags: ['CreateTenantJob'], retry: 5

    def perform(tenant)
      tenant_record = Tenant.find_by(slug: tenant)

      return unless tenant_record

      %i[storage output].map do |db_name|
        Tenant.create_db_tenant(tenant, db_name)
      end
    end
  end
end
