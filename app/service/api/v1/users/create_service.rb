# frozen_string_literal: true

module Api
  module V1
    module Users
      class CreateService
        include AppService

        def initialize(parameters = {})
          super()
          @parameters = parameters
        end

        def call
          user = User.new(@parameters)
          user.save ? succeed_with(user) : fail_with_record(user)
        end
      end
    end
  end
end
