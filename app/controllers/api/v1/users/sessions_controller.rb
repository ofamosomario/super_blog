# frozen_string_literal: true

module Api
  module V1
    module Users
      class SessionsController < ApplicationController
        include ::Api::ResponseRenderable

        allow_unauthenticated_access only: %i[create]
        # rate_limit to: 10,
        #   within: 3.minutes,
        #   only: :create,
        #   with: -> { render(rate_limit) }

        def show
          render(json: format_user_response(Current.user), status: :ok)
        end

        def create
          user = User.authenticate_by(session_params)
          if user.present?
            start_new_session_for(user)
            resource(
              Current.session,
              Api::V1::Users::SessionSerializer,
              include: [ :user ],
              status: :ok,
            )
          else
            render(unauthorized)
          end
        end

        def destroy
          terminate_session
          redirect_to(new_session_path)
        end

        private

          def format_user_response(user)
            {
              data: {
                id: user.id.to_s,
                type: "users",
                attributes: {
                  first_name: user.first_name,
                  last_name: user.last_name,
                  email_address: user.email_address,
                  roles: user.roles
                }
              }
            }
          end

          # Only allow a list of trusted parameters through.
          def session_params
            params
              .require(:data)
              .require(:attributes)
              .permit(:email_address, :password)
          end
      end
    end
  end
end
