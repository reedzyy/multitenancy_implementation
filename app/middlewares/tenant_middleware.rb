class TenantMiddleware
  class MissingAuthParamsError < StandardError; end
  class ForbiddenError < StandardError; end

  def initialize(app)
    @app = app
  end

  def call(env)
    tenant = !skip_set_tenant?(env) && define_tenant_by_user_key(env)

    switch_tenant(tenant, env)
  rescue Apartment::TenantNotFound
    [404, { 'Content-Type' => 'application/json' }, [{ status: 'error', message: 'Tenant not found' }.to_json]]
  rescue MissingAuthParamsError
    [403, { 'Content-Type' => 'application/json' }, [{ status: 'error', message: 'Auth params are missing' }.to_json]]
  rescue ForbiddenError
    [
      403,
      { 'Content-Type' => 'application/json' },
      [{ status: 'error', message: 'You don’t have permission to access this tenant' }.to_json]
    ]
  end

  private

  def switch_tenant(tenant, env)
    if tenant.present?
      Current.tenant = tenant
      Tenant.switch_db_tenant(Current.tenant.slug, select_db(env)) do
        @app.call(env)
      end
    else
      @app.call(env)
    end
  end

  def select_db(env)
    return :main if select_main_db?(env)

    env['PATH_INFO']&.include?('/output/') ? :output : :storage
  end

  def define_tenant_by_user_key(env)
    request = ActionDispatch::Request.new(env)
    http_referer = request.referer
    key = request.params[:key]

    raise MissingAuthParamsError unless http_referer && key

    fetch_tenant_slug(http_referer, key)
  end

  def fetch_tenant_slug(http_referer, key)
    tenant = Tenant.joins(:user).find_by(users: { key: })

    raise ForbiddenError unless tenant && tenant.domain == http_referer

    tenant
  end

  def skip_set_tenant?(env)
    env['PATH_INFO']&.start_with?(
      '/sidekiq',
      '/up',
      '/api-docs',
      '/api/v1/users'
    )
  end

  def select_main_db?(env)
    endpoints = %w[product specific endpoints]

    endpoints.any? { |el| env['PATH_INFO']&.include?(el) }
  end
end
