# frozen_string_literal: true

module Api
  module ResponseRenderable
    extend ActiveSupport::Concern

    def collection(records, serializer, include: nil)
      render(json: records, each_serializer: serializer, include: include, status: :ok)
    end

    def resource(record, serializer, include: [], status: :ok)
      render(
        json: record,
        serializer: serializer,
        adapter: :json_api,
        include: include,
        status: status,
      )
    end

    def bad_request(detail)
      {
        json: {
          errors: [
            {
              status: "400",
              title: "Bad Request",
              detail: detail
            }
          ]
        },
        status: :bad_request
      }
    end

    def forbidden(detail = "You do not have permission to perform this action.")
      {
        json: {
          errors: [
            {
              status: "403",
              title: "Forbidden",
              detail: detail
            }
          ]
        },
        status: :forbidden
      }
    end


    def no_content
      {
        json: {
          data: {
            status: "204",
            title: "No Content",
            detail: "The request was successfully processed but no content is returned."
          }
        },
        status: :no_content
      }
    end

    def not_found(resource_name, message: nil)
      {
        json: {
          errors: [
            {
              status: 404,
              title: message || "#{resource_name} Not Found",
              detail: message || "The requested #{resource_name.downcase} could not be found."
            }
          ]
        },
        status: :not_found
      }
    end

    def rate_limit
      {
        json: {
          errors: [
            {
              status: "429",
              title: "Too Many Requests",
              detail: "You have exceeded the allowed number of login attempts. Please try again later."
            }
          ]
        },
        status: :too_many_requests
      }
    end

    def success(detail: "Your request was successfully processed.")
      {
        json: {
          data: {
            status: "200",
            title: "Success",
            detail: detail
          }
        },
        status: :ok
      }
    end

    def unauthorized
      {
        json: {
          errors: [
            {
              status: "401",
              title: "Unauthorized",
              detail: "You are not authorized to access this resource."
            }
          ]
        },
        status: :unauthorized
      }
    end

    def unprocessable(resource)
      model_errors = resource.try(:record)&.errors || resource.errors
      {
        json: {
          errors: model_errors.map do |error|
            {
              status: "422",
              source: { pointer: "/data/attributes/#{error.attribute}" },
              title: "Invalid Attribute",
              detail: "#{error.attribute.to_s.humanize} #{error.message}"
            }
          end
        },
        status: :unprocessable_entity
      }
    end
  end
end
