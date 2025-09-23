# frozen_string_literal: true

require "spec_helper"
require "swagger_helper"

RSpec.describe Api::V1::Users::SessionsController,
  swagger_doc: "v1/swagger.yaml",
  type: :request do
  let!(:user) { create(:user) }
  let!(:Authorization) { "" }

  path "/api/v1/users/sessions" do
    post "Authenticate a user" do
      tags "Sessions"
      description "Authenticate a user on the session"
      operationId "authenticateUser"
      consumes "application/json"
      produces "application/json"
      security [ { "Bearer": [] } ]
      parameter name: :params,
        in: :body,
        schema: { "$ref" => "#/components/schemas/sessions" }

      let(:params) do
        {
          data: {
            attributes: {
              email_address: user.email_address,
              password: user.password
            }
          }
        }
      end

      response "200", "User authenticated successfully" do
        run_test! do |response|
          response_body = JSON.parse(response.body)
          expect(response_body["data"]["attributes"]["token"]).to be_present
        end
      end

      response "401", "Unauthorized" do
        let(:params) do
          {
            data: {
              attributes: {
                email_address: "wrong@super_blog.com",
                password: "wrongpassword"
              }
            }
          }
        end

        run_test! do |response|
          response_body = JSON.parse(response.body)
          expect(response_body["errors"].first["title"]).to eq("Unauthorized")
        end
      end
    end
  end
end
