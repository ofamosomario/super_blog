# frozen_string_literal: true

require "swagger_helper"

RSpec.describe Api::V1::PostsController, swagger_doc: "v1/swagger.yaml", type: :request do
  path "/api/v1/posts" do
    let(:Authorization) { nil }

    get "List top posts by average rating" do
      tags "Posts"
      description "Returns posts ordered by average rating (DESC). " \
      "Tie-breaks by rates_count and posts.id DESC."
      produces "application/json"

      parameter name: :limit, in: :query, required: false, type: :integer,
                description: "How many posts to return (default 10, max 100)."
      parameter name: :min_rates, in: :query, required: false, type: :integer,
                description: "Minimum number of ratings a post must have to be included."

      response "200", "Returns top N posts by avg rating" do
        let!(:user) { create(:user) }
        let!(:session) { create(:session, user: user) }
        let!(:Authorization) { "Bearer #{session.token}" }
        let(:limit) { 2 }

        before do
          u1 = create(:user)
          u2 = create(:user)
          u3 = create(:user)

          @p1 = create(:post, title: "Post One", body: "Body 1", user: u1)
          @p2 = create(:post, title: "Post Two", body: "Body 2", user: u1)
          @p3 = create(:post, title: "Post Three", body: "Body 3", user: u1)

          create(:rate, post: @p1, user: u1, value: 5)
          create(:rate, post: @p1, user: u2, value: 5)

          create(:rate, post: @p2, user: u3, value: 4)

          create(:rate, post: @p3, user: u1, value: 3)
          create(:rate, post: @p3, user: u2, value: 3)
          create(:rate, post: @p3, user: u3, value: 3)
        end

        run_test! do |response|
          json = JSON.parse(response.body)

          expect(json).to be_an(Array)
          expect(json.size).to eq(2)

          json.each do |item|
            expect(item.keys).to contain_exactly("id", "title", "body")
          end

          expect(json.first["title"]).to eq("Post One")
          expect(json.second["title"]).to eq("Post Two")
        end
      end

      response "200", "Applies min_rates filter" do
        let(:limit) { 10 }
        let(:min_rates) { 2 }

        before do
          u1 = create(:user)
          u2 = create(:user)
          u3 = create(:user)

          @p1 = create(:post, title: "Post One", body: "Body 1", user: u1)
          @p2 = create(:post, title: "Post Two", body: "Body 2", user: u1)
          @p3 = create(:post, title: "Post Three", body: "Body 3", user: u1)

          create(:rate, post: @p1, user: u1, value: 5)
          create(:rate, post: @p1, user: u2, value: 5)

          create(:rate, post: @p2, user: u3, value: 4)

          create(:rate, post: @p3, user: u1, value: 3)
          create(:rate, post: @p3, user: u2, value: 3)
          create(:rate, post: @p3, user: u3, value: 3)
        end

        run_test! do |response|
          json = JSON.parse(response.body)
          expect(json).to be_an(Array)

          expect(json.first["title"]).to eq("Post One")
          expect(json.second["title"]).to eq("Post Three")

          json.each do |item|
            expect(item.keys).to contain_exactly("id", "title", "body")
          end
        end
      end
    end

    post "Create a post" do
      tags "Posts"
      description "Create a new post with title/body/user login and user ip. " \
      "If user doesn't exist, it is created."
      consumes "application/json"
      produces "application/json"
      security [ { Bearer: [] } ]

      parameter name: :params, in: :body,
      schema: { "$ref" => "#/components/schemas/post" }

      response "201", "Post created (authenticated)" do
        let!(:user) { create(:user) }
        let!(:session) { create(:session, user: user) }
        let!(:Authorization) { "Bearer #{session.token}" }

        let(:params) do
          {
            data: {
              attributes: {
                title: "Another great day in earth",
                body: "Sai hi to everything is awesome!",
                ip_address: "2001:db8::1"
              }
            }
          }
        end

        run_test! do |response|
          json = JSON.parse(response.body)
          expect(json["data"]).to be_present
          expect(json["data"]["type"]).to eq("posts").or be_present
          expect(json["data"]["attributes"]["title"]).to eq("Another great day in earth")

          expect(json["included"]).to be_present
          user_included = json["included"].find { |inc| inc["type"] == "users" }
          expect(user_included).to be_present
          expect(user_included["attributes"]["email-address"]).to eq(user.email_address)

          expect(Post.where(title: "Another great day in earth", user: user)).to exist
        end
      end

      response "201", "Post created (guest user is created)" do
        let(:guest_email) { "guest_#{SecureRandom.hex(4)}@example.com" }
        let(:new_password) { "Secr3t!#{rand(100)}" }

        let(:params) do
          {
            data: {
              attributes: {
                title: "Say hi to the guest user!",
                body:  "Hey, I'm a guest user posting here.",
                ip_address: "203.0.113.10",
                email_address: guest_email,
                password: new_password
              }
            }
          }
        end

        run_test! do |response|
          json = JSON.parse(response.body)

          created_user = User.find_by(email_address: guest_email)
          expect(created_user).to be_present
          expect(created_user.authenticate(new_password)).to be_truthy

          expect(Post.where(title: "Say hi to the guest user!", user: created_user)).to exist

          expect(json["included"]).to be_present
          inc_user = json["included"].find { |inc| inc["type"] == "users" }
          expect(inc_user).to be_present
          expect(inc_user["attributes"]["email-address"]).to eq(guest_email)
        end
      end

      response "422", "Validation errors" do
        let(:params) do
          {
            data: {
              attributes: {
                body: "",
                email_address: "new_guest@example.com",
                password: "123456"
              }
            }
          }
        end

        run_test! do |response|
          json = JSON.parse(response.body)
          expect(json["errors"]).to be_present
        end
      end
    end
  end
end
