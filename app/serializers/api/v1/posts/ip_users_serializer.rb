# frozen_string_literal: true

module Api
  module V1
    module Posts
      class IpUsersSerializer < ActiveModel::Serializer
        type :ip_users
        attributes :ip, :users

        def id
          object.ip
        end
      end
    end
  end
end
