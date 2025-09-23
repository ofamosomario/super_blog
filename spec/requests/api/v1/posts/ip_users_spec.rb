# frozen_string_literal: true

require "swagger_helper"

RSpec.describe Api::V1::Posts::IpUsersController, swagger_doc: "v1/swagger.yaml", type: :request do
  path "/api/v1/posts/ip_users" do
    let(:Authorization) { nil }

    get "List IPs that were posted by several different users" do
      tags "Posts"
      description "Returns IPs with an array of distinct user emails who posted from them. " \
                  "Filtered by min_users (default 2). Ordered by user count desc."
      produces "application/json"

      parameter name: :limit, in: :query, required: false, type: :integer,
                description: "How many IP groups to return (default 50, max 1000)."
      parameter name: :min_users, in: :query, required: false, type: :integer,
                description: "Minimum number of distinct users that must have posted from the same IP."

      response "200", "Returns grouped IPs with users" do
        let(:limit) { 10 }
        let(:min_users) { 2 }

        before do
          u1 = create(:user, email_address: "mario@example.com")
          u2 = create(:user, email_address: "ricardo@example.com")
          u3 = create(:user, email_address: "junior@example.com")

          create(:post, ip_address: "203.0.113.10", user: u1)
          create(:post, ip_address: "203.0.113.10", user: u2)

          create(:post, ip_address: "198.51.100.7", user: u3)
        end

        run_test! do |response|
          json = JSON.parse(response.body)

          expect(json["data"]).to be_an(Array)
          expect(json["data"].size).to eq(1)

          ip_entry = json["data"].first
          expect(ip_entry["type"]).to eq("ip-users")
          expect(ip_entry["attributes"]["ip"]).to eq("203.0.113.10")
          expect(ip_entry["attributes"]["users"]).to match_array(%w[mario@example.com ricardo@example.com])
        end
      end

      response "200", "Returns multiple IP groups when available" do
        let(:limit) { 10 }
        let(:min_users) { 2 }

        before do
          u1 = create(:user, email_address: "mario@example.com")
          u2 = create(:user, email_address: "ricardo@example.com")
          u3 = create(:user, email_address: "junior@example.com")
          u4 = create(:user, email_address: "eduardo@example.com")

          create(:post, ip_address: "203.0.113.10", user: u1)
          create(:post, ip_address: "203.0.113.10", user: u2)

          create(:post, ip_address: "198.51.100.7", user: u2)
          create(:post, ip_address: "198.51.100.7", user: u3)
          create(:post, ip_address: "198.51.100.7", user: u4)
        end

        run_test! do |response|
          json = JSON.parse(response.body)

          expect(json["data"]).to be_an(Array)
          expect(json["data"].size).to eq(2)

          ips = json["data"].map { |i| i["attributes"]["ip"] }
          expect(ips).to include("203.0.113.10", "198.51.100.7")

          group = json["data"].find { |i| i["attributes"]["ip"] == "198.51.100.7" }
          expect(group["attributes"]["users"]).to match_array(
            %w[ricardo@example.com junior@example.com eduardo@example.com]
          )
        end
      end
    end
  end
end
