module Api
  module V1
    module Routes
      def self.extended(router)
        router.instance_exec do
          namespace :api, defaults: { format: :json } do
            namespace :v1 do
              resources :users, only: %i[create]

              resources :tenants do
                collection do
                  put 'update_tenant_attributes', to: 'tenants#update_tenant_attributes'
                end
              end
            end
          end
        end
      end
    end
  end
end
