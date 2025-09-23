# frozen_string_literal: true

module Api
  module V1
    module Passwords
      class ResetService
        include AppService

        attr_accessor :email_address

        validates :email_address, presence: true

        def initialize(email_address)
          super()
          self.email_address = email_address
        end

        def call
          user = User.find_by(email_address: email_address)

          if user
            begin
              PasswordsMailer.reset(user).deliver_later
              succeed_with(user)
            rescue StandardError => e
              fail_with_message(:base, "Error sending reset email: #{e.message}")
            end
          else
            fail_with_message(:email_address, "not found in the database")
          end
        end
      end
    end
  end
end
