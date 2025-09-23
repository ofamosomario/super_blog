# frozen_string_literal: true

module Api
  module V1
    class PostsController < ApplicationController
      include ::Api::ResponseRenderable
      allow_unauthenticated_access only: %i[ index create ]
      before_action :optional_authentication, only: %i[create]

      def index
        limit = params[:limit]
        min_rates = params[:min_rates]

        service = Api::V1::Posts::FetchService.call(limit: limit, min_rates: min_rates)

        if service.success?
          render json: service.record,
                  each_serializer: Api::V1::TopPostSerializer,
                  adapter: :attributes
        else
          render(unprocessable(service))
        end
      end

      # POST api/v1/posts
      def create
        service = Api::V1::Posts::CreateService.call(
          current_user: Current.user,
          post_attrs: post_params,
          guest_user_attrs: guest_user_params
        )

        if service.success?
          start_new_session_for(service.user) if service.user_created?
          resource(
            service.record,
            Api::V1::PostSerializer,
            include: [ :user ],
            status: :created
          )
        else
          render(unprocessable(service))
        end
      end

      private
        # Only allow a list of trusted parameters through.
        def post_params
          params.require(:data).permit(attributes: [ :title, :body, :ip_address ])
        end

      def guest_user_params
        params.require(:data).permit(attributes: [ :email_address, :password ])
      end
    end
  end
end
