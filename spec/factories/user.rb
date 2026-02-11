# frozen_string_literal: true

FactoryBot.define do
  factory :user do
    sequence(:key) { |n| "#{Faker::Alphanumeric.alpha(number: 10)}#{n}" }
    tenant
  end
end
