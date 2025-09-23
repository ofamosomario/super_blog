# frozen_string_literal: true

module Api
  module V1
    module Posts
      class CreateService
        include AppService

        def initialize(current_user:, post_attrs:, guest_user_attrs:)
          super()
          @current_user = current_user
          @post_attrs = post_attrs || {}
          @guest_user_attrs = guest_user_attrs || {}
          @created_user = nil
          @user_created = false
        end

        def call
          user = resolve_user
          return if user.nil?

          post = user.posts.build(
            title: @post_attrs[:attributes][:title],
            body:  @post_attrs[:attributes][:body]
          )
          post.ip_address = @post_attrs[:attributes][:ip_address] if @post_attrs[:attributes][:ip_address].present?

          if post.save
            succeed_with(post)
          else
            fail_with_record(post)
          end
        end

        def user
          @current_user || @created_user
        end

        def user_created?
          @user_created
        end

        private

        def resolve_user
          return @current_user if @current_user.present?

          email_address = @guest_user_attrs[:attributes][:email_address].to_s.strip
          password = @guest_user_attrs[:attributes][:password].to_s

          user_result = Api::V1::Users::CreateService.call({
            email_address: email_address,
            password: password
          })

          if user_result.success?
            @created_user = user_result.record
            @user_created = true
            @created_user
          else
            fail_with_record(user_result.record)
            nil
          end
        end
      end
    end
  end
end
