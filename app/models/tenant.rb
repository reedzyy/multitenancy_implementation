class Tenant < ApplicationOutputRecord
  extend TenantSwitcher

  has_one :user, dependent: :destroy

  validates :slug, presence: true, uniqueness: true
end
