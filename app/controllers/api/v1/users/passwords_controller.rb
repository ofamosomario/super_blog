# frozen_string_literal: true

module Api
  module V1
    module Users
      class PasswordsController < ApplicationController
        include ::Api::ResponseRenderable
        allow_unauthenticated_access
        before_action :set_user_by_token, only: %i[ update ]

        def create
          service = Api::V1::Passwords::ResetService.call(password_params[:email_address])

          if service.success?
            render(success)
          else
            render(unprocessable(service))
          end
        end

        def update
          service = Api::V1::Passwords::UpdateService.call(@user, password_params)

          if service.success?
            success("Password has been reset.")
          else
            render(unprocessable(service))
          end
        end

        private

          def password_params
            params.require(:data).expect(attributes: [ :email_address, :password, :password_confirmation ])
          end

          def set_user_by_token
            @user = User.find_by(password_reset_token: params[:token])
            if @user.nil?
              render(not_found(User.name))
            end
          end
      end
    end
  end
end
