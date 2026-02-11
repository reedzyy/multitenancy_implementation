module Api
  module V1
    class UsersController < BaseController
      def create
        result = create_resources

        if result
          register_success(result)
        else
          register_failed
        end
      end

      private

      def register_success(resource)
        Tenants::CreateTenantJob.perform_async(resource.tenant.slug)

        render_success UserResource.new(resource).serializable_hash, status: :created
      end

      def register_failed
        unprocessable_entity(message: 'Key is not valid or user has already created')
      end

      def sign_up_params
        params.permit(:key, :domain)
      end

      def create_resources
        ActiveRecord::Base.transaction do
          user = User.new(key: sign_up_params[:key])

          user.tenant = create_new_tenant!
          user.save

          raise ActiveRecord::Rollback unless user.persisted?

          user
        end
      end

      def create_new_tenant!
        slug = sign_up_params[:domain].downcase.gsub(/\./, '-')
        slug = "#{slug}-#{SecureRandom.hex(4)}" while Tenant.exists?(slug:)

        Tenant.create!(domain: sign_up_params[:domain], slug:)
      end
    end
  end
end
