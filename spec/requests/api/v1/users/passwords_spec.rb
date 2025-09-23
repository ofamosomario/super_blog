# frozen_string_literal: true

require "spec_helper"
require "swagger_helper"

RSpec.describe Api::V1::Users::PasswordsController,
  swagger_doc: "v1/swagger.yaml",
  type: :request do
  let!(:user) { create(:user) }
  let!(:Authorization) { "" }

  path "/api/v1/users/passwords" do
    post "Reset user password" do
      tags "Users"
      description "Reset the user password"
      operationId "resetUserPassword"
      consumes "application/json"
      produces "application/json"
      security [ { "Bearer": [] } ]
      parameter name: :params,
        in: :body,
        schema: { "$ref" => "#/components/schemas/recover_password" }

      let(:params) do
        {
          data: {
            attributes: {
              email_address: user.email_address
            }
          }
        }
      end

      response "200", "The password link has been sent" do
        run_test! do |response|
          response_body = JSON.parse(response.body)
          expect(response_body["data"]["detail"]).to eq("Your request was successfully processed.")
        end
      end

      response "422", "User not found" do
        let(:params) do
          {
            data: {
              attributes: {
                email_address: Faker::Internet.email
              }
            }
          }
        end

        run_test! do |response|
          response_body = JSON.parse(response.body)
          expect(response_body["errors"].first["detail"]).to eq("Email address not found in the database")
        end
      end
    end
  end
end
