# frozen_string_literal: true

module Api
  module V1
    module Posts
      class RateSerializer < ActiveModel::Serializer
        attributes :id, :value, :post_average_rating, :created_at, :updated_at

        belongs_to :user, serializer: Api::V1::UserSerializer
        belongs_to :post, serializer: Api::V1::PostSerializer

        def post_average_rating
          object.post_average_rating
        end
      end
    end
  end
end
