module Api
  module V1
    class UsersController < BaseController
      def me
        render json: current_user, serializer: UserSerializer
      end

      def show
        user = User.find(params[:id])
        render json: user, serializer: UserSerializer
      end
    end
  end
end

