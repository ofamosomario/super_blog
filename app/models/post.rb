# frozen_string_literal: true

class Post < ApplicationRecord
  belongs_to :user
  has_many :rates, dependent: :destroy

  with_options presence: true do
    validates :title
    validates :body
    validates :ip_address
  end

  def average_rating
    rates.average(:value).to_f.round(2)
  end
end
