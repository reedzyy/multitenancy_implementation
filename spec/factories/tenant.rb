# frozen_string_literal: true

FactoryBot.define do
  factory :tenant do
    sequence(:domain) { |n| "#{Faker::Alphanumeric.alpha(number: 10)}#{n}" }
    sequence(:slug) { |n| "#{Faker::Alphanumeric.alpha(number: 10)}#{n}" }
  end
end
