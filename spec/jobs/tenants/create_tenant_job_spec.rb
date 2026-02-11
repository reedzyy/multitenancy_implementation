# frozen_string_literal: true

require 'rails_helper'

describe Tenants::CreateTenantJob, type: :job do
  let(:user) { create(:user) }
  let(:tenant) { create(:tenant, slug: 'test-company', user:) }

  describe '.perform_async' do
    subject(:job) { described_class.perform_async(tenant.slug) }

    it { expect { job }.to change(described_class.jobs, :size).by(1) }

    it 'enqueues job' do
      job
      expect(described_class.queue).to eq('operations')
    end
  end

  describe '.perform' do
    subject(:job) { described_class.new.perform(tenant.slug) }

    it 'create an object of Apartment::Tenant class' do
      job
      expect(Apartment.connection).to be_schema_exists(tenant.slug)
    end
  end
end
