# frozen_string_literal: true

module Api
  module V1
    module Posts
      module Rates
        class CreateService
          include AppService

          def initialize(user = nil, parameters = {})
            super()
            @parameters = parameters
            @user = user
          end

          def call
            return fail_with_message(:user, "User not found") if user.blank?

            ActiveRecord::Base.transaction do
              find_post || return
              create_or_update_rate || return
            end

            succeed_with(rate)
          end

          private

          attr_reader :parameters, :user, :rate

          def find_post
            @post = Post.find_by(id: parameters[:post_id])
            return true if @post

            fail_with_message(:post, "not found")
          end

          def create_or_update_rate
            @rate = Rate.find_or_initialize_by(
              post_id: parameters[:attributes][:post_id],
              user_id: user.id
            )

            rate.value = parameters[:attributes][:value]

            if rate.save
              true
            else
              fail_with_record(rate)
              false
            end
          end
        end
      end
    end
  end
end
