class UserResource < BaseResource
  attributes :id

  association_fields :tenant, fields: %w[domain]
end
