# frozen_string_literal: true

FactoryBot.define do
  factory :post do
    title { Faker::Lorem.sentence(word_count: 3) }
    body { Faker::Lorem.paragraph }
    ip_address { Faker::Internet.ip_v4_address }
    association :user
  end
end
