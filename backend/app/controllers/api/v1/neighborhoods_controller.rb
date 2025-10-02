module Api
  module V1
    class NeighborhoodsController < BaseController
      skip_before_action :authenticate_user!, only: [:index, :show]

      def index
        neighborhoods = Neighborhood.active.includes(:mayor_titles)
        render json: neighborhoods, each_serializer: NeighborhoodSerializer, current_user: current_user
      end

      def show
        neighborhood = Neighborhood.find(params[:id])
        week_start, week_end = current_week_range

        leaderboard_data = neighborhood.leaderboard(week_start, week_end).limit(10).map do |user|
          {
            user_id: user.id,
            name: user.display_name,
            email: user.email,
            score: user.total_points.to_i
          }
        end

        recent_events = neighborhood.score_events
                                   .includes(:user)
                                   .for_week(week_start, week_end)
                                   .recent
                                   .limit(20)

        render json: {
          id: neighborhood.id,
          name: neighborhood.name,
          emoji: neighborhood.emoji,
          color: neighborhood.color,
          leaderboard: leaderboard_data,
          recent_score_events: ActiveModelSerializers::SerializableResource.new(
            recent_events,
            each_serializer: ScoreEventSerializer
          ).as_json
        }
      end

      def recompute
        require_admin!
        neighborhood = Neighborhood.find(params[:id])

        # Trigger recompute service
        WeeklyPointsService.new(neighborhood).recompute

        render json: { message: 'Recomputation triggered successfully' }, status: :ok
      end
    end
  end
end

