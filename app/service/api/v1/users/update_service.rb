# frozen_string_literal: true

module Api
  module V1
    module Users
      class UpdateService
        include AppService

        def initialize(user, parameters = {})
          super()
          @user = user
          @parameters = parameters
        end

        def call
          return fail_with_message(:user, "User not found") if user.blank?

          if user.update(parameters)
            succeed_with(user)
          else
            fail_with_record(user)
          end
        end

        private

          attr_reader :user, :parameters
      end
    end
  end
end
