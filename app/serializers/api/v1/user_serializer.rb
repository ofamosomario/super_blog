# frozen_string_literal: true

module Api
  module V1
    class UserSerializer < ActiveModel::Serializer
      attributes \
        :id,
        :email_address
    end
  end
end
