# frozen_string_literal: true

require 'rails_helper'

RSpec.describe TenantMiddleware, type: :middleware do
  subject(:tenant_middleware) { described_class.new(app) }

  let(:app) { ->(env) { [200, env, 'app'] } }
  let(:user) { create(:user, key: 'KEY') }
  let(:tenant) { create(:tenant, domain: 'foo.example.com', slug: 'foo-example-com', user:) }

  context 'when the request has a key and a domain' do
    let(:env) do
      {
        'HTTP_REFERER' => 'foo.example.com',
        'rack.input' => StringIO.new('key=KEY'),
        'QUERY_STRING' => 'key=KEY'
      }
    end

    before { allow(Apartment::Tenant).to receive(:switch).with(tenant.slug) { app.call(env) } }

    it 'switches to the tenant database' do
      Tenant.create_db_tenant(tenant.slug, :storage)
      tenant_middleware.call(env)
      expect(Apartment::Tenant).to have_received(:switch).with(tenant.slug)
    end

    context 'when the request auth params are not valid' do
      let(:env) do
        {
          'HTTP_REFERER' => 'bad.foo.example.com',
          'rack.input' => StringIO.new('key=KEY'),
          'QUERY_STRING' => 'key=KEY'
        }
      end

      it 'responds with a 403 status code' do
        status, _headers, _body = tenant_middleware.call(env)
        expect(status).to eq(403)
      end

      it 'responds with an error message' do
        _status, _headers, body = tenant_middleware.call(env)
        expect(JSON.parse(body.first)['message']).to eq('You don’t have permission to access this tenant')
      end
    end

    context 'when the tenant database does not exist' do
      before { allow(Apartment::Tenant).to receive(:switch).and_raise(Apartment::TenantNotFound) }

      it 'responds with a 404 status code' do
        status, _headers, _body = tenant_middleware.call(env)
        expect(status).to eq(404)
      end

      it 'responds with an error message' do
        _status, _headers, body = tenant_middleware.call(env)
        expect(JSON.parse(body.first)['message']).to eq('Tenant not found')
      end
    end
  end

  context 'when the request does not have a key' do
    let(:env) do
      {
        'HTTP_REFERER' => 'foo.example.com',
        'rack.input' => StringIO.new(''),
        'QUERY_STRING' => ''
      }
    end

    before do
      allow(Apartment::Tenant).to receive(:switch)
    end

    it 'does not switch to any tenant database' do
      tenant_middleware.call(env)
      expect(Apartment::Tenant).not_to have_received(:switch)
    end

    it 'responds with a 403 status code' do
      status, _headers, _body = tenant_middleware.call(env)
      expect(status).to eq(403)
    end

    it 'responds with an error message' do
      _status, _headers, body = tenant_middleware.call(env)
      expect(JSON.parse(body.first)['message']).to eq('Auth params are missing')
    end
  end

  context 'when the request does not have a domain' do
    let(:env) do
      {
        'rack.input' => StringIO.new('key=KEY'),
        'QUERY_STRING' => 'key=KEY'
      }
    end

    before { allow(Apartment::Tenant).to receive(:switch) }

    it 'does not switch to any tenant database' do
      tenant_middleware.call(env)
      expect(Apartment::Tenant).not_to have_received(:switch)
    end

    it 'responds with a 403 status code' do
      status, _headers, _body = tenant_middleware.call(env)
      expect(status).to eq(403)
    end

    it 'responds with an error message' do
      _status, _headers, body = tenant_middleware.call(env)
      expect(JSON.parse(body.first)['message']).to eq('Auth params are missing')
    end
  end
end
