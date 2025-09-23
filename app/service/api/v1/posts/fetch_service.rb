# frozen_string_literal: true

module Api
  module V1
    module Posts
      class FetchService
        include AppService

        DEFAULT_LIMIT = 10
        MAX_LIMIT = 100

        def initialize(limit: DEFAULT_LIMIT, min_rates: 0)
          super()
          @limit = limit.to_i.clamp(1, MAX_LIMIT)
          @min_rates = min_rates.to_i
        end

        def call
          posts = Post
            .left_joins(:rates)
            .select(<<~SQL.squish)
              posts.*,
              COALESCE(AVG(rates.value), 0) AS avg_rating,
              COUNT(rates.id) AS rates_count
            SQL
            .group("posts.id")
            .having("COUNT(rates.id) >= ?", @min_rates)
            .order(Arel.sql("avg_rating DESC, rates_count DESC, posts.id DESC"))
            .limit(@limit)

          succeed_with(posts)
        rescue => e
          fail_with_message(:base, e.message)
        end
      end
    end
  end
end
