# frozen_string_literal: true

module Api
  module V1
    module Posts
      module IpUsers
        class FetchService
          include AppService

          DEFAULT_LIMIT = 50
          MAX_LIMIT = 1000

          def initialize(min_users:, limit: DEFAULT_LIMIT)
            super()
            @min_users = min_users.to_i
            @limit = limit.to_i.clamp(1, MAX_LIMIT)
          end

          def call
            rows = ::Post
              .joins(:user)
              .where.not(ip_address: nil)
              .select(<<~SQL.squish)
                posts.ip_address AS ip,
                ARRAY_AGG(DISTINCT users.email_address) AS users,
                COUNT(DISTINCT users.id) AS users_count
              SQL
              .group("posts.ip_address")
              .having("COUNT(DISTINCT users.id) >= #{@min_users}")
              .order(Arel.sql("users_count DESC, posts.ip_address ASC"))
              .limit(@limit)

            succeed_with(rows)
          rescue => e
            fail_with_message(:base, e.message)
          end
        end
      end
    end
  end
end
