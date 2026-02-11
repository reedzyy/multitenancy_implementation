module TenantSwitcher
  extend ActiveSupport::Concern

  def tenant_exists?(tenant)
    tenant.present? && schema_exists?(tenant, :storage) && schema_exists?(tenant, :output)
  end

  def switch_db_tenant(slug, db_name, &blk)
    with_db(db_name) do
      schema = Apartment.connection.schema_exists?(slug) ? slug : 'public'
      Apartment::Tenant.switch(schema) do
        yield(blk)
      end
    end
  end

  def create_db_tenant(slug, db_name)
    with_db(db_name) do
      Apartment::Tenant.create(slug) unless Apartment.connection.schema_exists?(slug)
    end
  end

  def schema_exists?(slug, db_name)
    with_db(db_name) { Apartment.connection.schema_exists?(slug) }
  end

  def current_db_name
    ActiveRecord::Base.connection.pool.db_config.name
  end

  private

  def with_db(db, &blk)
    ActiveRecord::Base.connected_to(role: db) do
      yield(blk)
    end
  end
end
