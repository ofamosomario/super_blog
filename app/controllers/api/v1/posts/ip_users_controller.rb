# frozen_string_literal: true

module Api
  module V1
    module Posts
      class IpUsersController < ApplicationController
        allow_unauthenticated_access only: [ :index ]

        def index
          min_users = params.fetch(:min_users, 2).to_i.clamp(2, 1000)
          limit = params.fetch(:limit, 50).to_i.clamp(1, 1000)

          service = Api::V1::Posts::IpUsers::FetchService.call(
            min_users: min_users,
            limit: limit
          )

          if service.success?
            render json: service.record,
                  each_serializer: Api::V1::Posts::IpUsersSerializer
          else
            render(unprocessable(service))
          end
        end
      end
    end
  end
end
