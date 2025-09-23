# frozen_string_literal: true

FactoryBot.define do
  factory :rate do
    association :user
    association :post
    value { 3 }
  end
end
