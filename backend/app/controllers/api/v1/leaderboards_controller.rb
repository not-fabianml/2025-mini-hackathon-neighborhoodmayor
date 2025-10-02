module Api
  module V1
    class LeaderboardsController < BaseController
      skip_before_action :authenticate_user!, only: [:global]

      def global
        week_start, week_end = current_week_range

        top_users = User.joins(:score_events)
                       .where(score_events: { occurred_at: week_start..week_end })
                       .group('users.id')
                       .select('users.*, SUM(score_events.points) as total_points')
                       .order('total_points DESC')
                       .limit(50)

        render json: top_users.map { |user|
          {
            id: user.id,
            display_name: user.display_name,
            email: user.email,
            score: user.total_points.to_i
          }
        }
      end
    end
  end
end

