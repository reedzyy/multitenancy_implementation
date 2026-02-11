# frozen_string_literal: true

module Api
  module V1
    class BaseController < ::ApplicationController
      wrap_parameters format: [:json]

      private

      def meta_info(_pagy = nil)
        {
          tenant_slug: Current.tenant&.slug || 'public'
        }
      end
    end
  end
end
