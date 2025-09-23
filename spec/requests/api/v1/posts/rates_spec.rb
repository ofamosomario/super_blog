# frozen_string_literal: true

require "swagger_helper"

RSpec.describe Api::V1::Posts::RatesController, swagger_doc: "v1/swagger.yaml", type: :request do
  path "/api/v1/posts/{post_id}/rates" do
    post "Rate a post" do
      tags "Posts"
      description "Rate a post. Each user can rate a post only once. If already rated, updates the rating."
      consumes "application/json"
      produces "application/json"
      security [ { Bearer: [] } ]

      parameter name: :post_id, in: :path, required: true, type: :integer
      parameter name: :params, in: :body
      # schema: { "$ref" => "#/components/schemas/rate" }

      response "201", "Post rated successfully" do
        let!(:user) { create(:user) }
        let!(:session) { create(:session, user: user) }
        let!(:Authorization) { "Bearer #{session.token}" }
        let!(:post_record) { create(:post, user: user) }
        let!(:post_id) { post_record.id }

        let(:params) do
          {
            data: {
              attributes: {
                post_id: post_id,
                value: 5
              }
            }
          }
        end

        run_test! do |response|
          json = JSON.parse(response.body)
          expect(json["data"]).to be_present
          expect(json["data"]["type"]).to eq("rates")

          expect(json["data"]["attributes"]["value"]).to eq(5)
          expect(json["data"]["attributes"]["post-average-rating"]).to eq(5.0)

          expect(json["data"]["relationships"]["post"]).to be_present
          expect(json["data"]["relationships"]["user"]).to be_present

          expect(Rate.where(post: post_record, user: user, value: 5)).to exist
        end
      end

      response "201", "Rating updated successfully" do
        let!(:user) { create(:user) }
        let!(:session) { create(:session, user: user) }
        let!(:Authorization) { "Bearer #{session.token}" }
        let!(:post_record) { create(:post, user: user) }
        let!(:post_id) { post_record.id }
        let!(:existing_rate) { create(:rate, post: post_record, user: user, value: 3) }

        let(:params) do
          {
            data: {
              attributes: {
                post_id: post_id,
                value: 3
              }
            }
          }
        end

        run_test! do |response|
          json = JSON.parse(response.body)
          expect(json["data"]["attributes"]["post-average-rating"]).to eq(3.0)
          expect(existing_rate.reload.value).to eq(3)
        end
      end

      response "422", "Validation errors - invalid rating value" do
        let!(:user) { create(:user) }
        let!(:session) { create(:session, user: user) }
        let!(:Authorization) { "Bearer #{session.token}" }
        let!(:post_record) { create(:post, user: user) }
        let!(:post_id) { post_record.id }

        let(:params) do
          {
            data: {
              attributes: {
                post_id: post_id,
                value: 6
              }
            }
          }
        end

        run_test! do |response|
          json = JSON.parse(response.body)
          expect(json["errors"]).to be_present
          expect(json["errors"].first["detail"]).to match(/must be between 1 and 5/)
        end
      end
    end
  end
end
