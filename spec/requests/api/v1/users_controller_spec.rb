# frozen_string_literal: true

require 'swagger_helper'

RSpec.describe Api::V1::UsersController, type: :request do
  path '/api/v1/users' do
    post 'Create a user' do
      tags 'Users'

      consumes 'application/json'
      produces 'application/json'

      parameter name: :params, in: :body, schema: {
        type: :object,
        properties: {
          key: { type: 'string' },
          domain: { type: 'string' }
        }
      }

      response 201, 'Created' do
        let(:params) { { key: 'KEY2', domain: 'test.company-name.com' } }

        schema type: :object,
               properties: {
                 status: { type: :string },
                 data: {
                   '$ref': '#/components/schemas/User'
                 },
                 meta: { type: :object }
               }

        run_test! do |response|
          json_response = JSON.parse(response.body)
          expect(json_response['data']['key']).to eq('KEY2')
          expect(json_response['data']['tenant']['domain']).to eq('test.company-name.com')
        end
      end

      response 422, 'Unprocessable Entity' do
        let(:params) { { key: 'KEY', domain: 'Another-test-company.dev.com' } }

        schema '$ref' => '#/components/schemas/ErrorResponse'

        run_test! do |response|
          json_response = JSON.parse(response.body)
          expect(json_response['message']).to include('Key is not valid or user has already created')
        end
      end
    end
  end
end
