# frozen_string_literal: true

module Api
  module V1
    module Posts
      class RatesController < ApplicationController
        include ::Api::ResponseRenderable

        def create
          service = Api::V1::Posts::Rates::CreateService.call(Current.user, rate_params)

          if service.success?
            resource(service.record,
              Api::V1::Posts::RateSerializer,
              include: [ :user, :post ],
              status: :created
            )
          else
            render(unprocessable(service))
          end
        end

        private

        def rate_params
          params.require(:data).permit(attributes: [ :post_id, :value ])
        end
      end
    end
  end
end
