# frozen_string_literal: true

FactoryBot.define do
  factory :session do
    user
    token { Digest::SHA1.hexdigest([ Time.now, rand ].join) }
  end
end
