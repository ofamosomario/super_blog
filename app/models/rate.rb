# frozen_string_literal: true

class Rate < ApplicationRecord
  belongs_to :user
  belongs_to :post

  RATING_RANGE = (1..5).freeze

  validates :user_id, uniqueness: { scope: :post_id, message: "can only rate a post once" }
  validates :value, inclusion: { in: RATING_RANGE, message: "must be between #{RATING_RANGE.first} and #{RATING_RANGE.last}" }

  validates :post, presence: true
  validates :user, presence: true

  def post_average_rating
    post.rates.average(:value).to_f.round(2)
  end
end
