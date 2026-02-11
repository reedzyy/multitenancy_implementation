# frozen_string_literal: true

require 'swagger_helper'

RSpec.describe Api::V1::TenantsController, type: :request do
  path '/api/v1/tenants/update_tenant_attributes' do
    parameter name: 'HTTP_REFERER', in: :header, type: :string, required: true
    let(:'HTTP_REFERER') { 'test.domain.com' }

    put 'Update user`s tenant attributes' do
      tags 'Tenants'

      consumes 'application/json'
      produces 'application/json'

      parameter name: :tenant, in: :body, schema: {
        '$ref': '#/components/schemas/Tenant'
      }

      parameter name: :params, in: :query, schema: {
        type: :object,
        properties: {
          key: { type: 'string' }
        }
      }

      response 200, 'Successful' do
        let(:tenant) { { domain: 'changed.domain.com' } }
        let(:params) { { key: 'KEY' } }

        schema type: :object,
               properties: {
                 status: { type: :string },
                 data: {
                   '$ref': '#/components/schemas/Tenant'
                 },
                 meta: { type: :object }
               }

        run_test! do |response|
          json_response = JSON.parse(response.body)
          expect(json_response['data']['domain']).to eq('changed.domain.com')
        end
      end
    end
  end
end
