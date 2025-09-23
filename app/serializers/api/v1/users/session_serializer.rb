  # frozen_string_literal: true

  module Api
    module V1
      module Users
        class SessionSerializer < ActiveModel::Serializer
          attributes :token

          belongs_to :user, serializer: Api::V1::UserSerializer

          def id
            nil
          end
        end
      end
    end
  end
