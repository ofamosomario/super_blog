# frozen_string_literal: true

module Api
  module V1
    class PostSerializer < ActiveModel::Serializer
      attributes :id, :title, :body, :ip_address, :average_rating, :created_at, :updated_at
      has_one :user

      def average_rating
        object.average_rating
      end
    end
  end
end
