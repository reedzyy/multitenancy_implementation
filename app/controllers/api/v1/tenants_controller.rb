module Api
  module V1
    class TenantsController < BaseController
      before_action :set_tenant

      def update_tenant_attributes
        Tenant.switch_db_tenant('public', :output) do
          if @tenant.update(tenant_params)
            render_success TenantResource.new(@tenant).serializable_hash
          else
            unprocessable_entity(message: @tenant.errors)
          end
        end
      end

      private

      def set_tenant
        @tenant = Current.tenant
      end

      def tenant_params
        params.require(:tenant).permit(:domain)
      end
    end
  end
end
