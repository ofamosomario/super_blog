# frozen_string_literal: true

module Api
  module V1
    class UsersController < ApplicationController
      include ::Api::ResponseRenderable
      allow_unauthenticated_access only: %i[create]
      # rate_limit to: 10,
      #   within: 3.minutes,
      #   only: :create,
      #   with: -> { render(rate_limit) }

      def create
        service = Api::V1::Users::CreateService.call(user_params)

        if service.success?
          start_new_session_for(service.record)
          render(
            json: Api::V1::Users::SessionSerializer.new(
              Current.session,
              include: [ :user ],
              adapter: :json_api,
            ),
            status: :created,
          )
        else
          render(unprocessable(service))
        end
      end

      def update
        service = Api::V1::Users::UpdateService.call(Current.user, user_params)

        if service.success?
          resource(service.record, Api::V1::UserSerializer, status: :ok)
        else
          render(unprocessable(service))
        end
      end

      private

        # Only allow a list of trusted parameters through.
        def user_params
          params.require(:data).expect(
            attributes: [
              :email_address,
              :password
            ],
          )
        end
    end
  end
end
