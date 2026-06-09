module Api
  module V1
    class UsersController < ApplicationController
      # GET /api/v1/me
      def me
        render json: UserSerializer.new(@current_user).serializable_hash[:data][:attributes]
      end
    end
  end
end
