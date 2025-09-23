# frozen_string_literal: true

require "spec_helper"
require "swagger_helper"

RSpec.describe Api::V1::UsersController, swagger_doc: "v1/swagger.yaml", type: :request do
  path "/api/v1/users" do
    let!(:Authorization) { "" }

    post "Create an user" do
      tags "Users"
      description "Create an user"
      operationId "createUser"
      consumes "application/json"
      produces "application/json"
      security [ { "Bearer": [] } ]
      parameter name: :params,
        in: :body,
        schema: { "$ref" => "#/components/schemas/user" }

      let(:params) do
        {
          data: {
            attributes: {
              email_address: Faker::Internet.email,
              password: Faker::Internet.password(min_length: 8)
            }
          }
        }
      end

      response "201", "User created" do
        run_test! do |response|
          response_body = JSON.parse(response.body)
          data_attributes = response_body["data"]["attributes"]
          expect(data_attributes["token"]).not_to be_nil
        end
      end

      response "422", "Invalid user" do
        let(:params) do
          {
            data: {
              attributes: {
                email_address: Faker::Internet.email,
                password: ""
              }
            }
          }
        end

        run_test! do |response|
          response_body = JSON.parse(response.body)
          expect(response_body["errors"].last["detail"]).to eq("Password is too short (minimum is 6 characters)")
        end
      end
    end
  end

  path "/api/v1/users/:id" do
    let!(:user) { create(:user, password: old_password, password_confirmation: old_password) }
    let!(:session) { create(:session, user: user) }
    let!(:Authorization) { "Bearer #{session.token}" }
    let(:old_password) { "OldP@ss123" }
    let(:new_password) { "NewP@ss456" }

    put "Update an user" do
      tags "Users"
      description "Update an user"
      consumes "application/json"
      produces "application/json"
      security [ { "Bearer": [] } ]
      parameter name: :params,
        in: :body,
        schema: { "$ref" => "#/components/schemas/user" }

      let(:params) do
        {
          data: {
            attributes: {
              password: new_password
            }
          }
        }
      end

      response "200", "User updated" do
        let(:id) { user.id }

        run_test! do |response|
          old_digest = user.password_digest
          user.reload
          expect(user.password_digest).not_to eq(old_digest)
        end
      end
    end
  end
end
