# frozen_string_literal: true

module Api
  module V1
    module Passwords
      class UpdateService
        include AppService

        def initialize(user, parameters = {})
          super()
          @user = user
          @parameters = parameters.slice(:password, :password_confirmation)
        end

        def call
          if @user.update(@parameters)
            succeed_with(@user)
          else
            fail_with_record(@user)
          end
        end

        private

          attr_reader :user, :parameters
      end
    end
  end
end
