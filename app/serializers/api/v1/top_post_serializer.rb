# frozen_string_literal: true

module Api
  module V1
    class TopPostSerializer < ActiveModel::Serializer
      attributes :id, :title, :body
    end
  end
end
