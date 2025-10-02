module Api
  module V1
    class BadgesController < BaseController
      def mine
        user_badges = current_user.user_badges.includes(:badge)

        badges_data = user_badges.map do |user_badge|
          BadgeSerializer.new(user_badge.badge, user_badge: user_badge).serializable_hash[:data][:attributes]
        end

        render json: badges_data
      end

      def index
        badges = Badge.all
        render json: badges, each_serializer: BadgeSerializer
      end
    end
  end
end

