module Api
  module V1
    class UsersController < BaseController
      before_action :set_user, only: [:show, :update, :destroy]

      # GET /api/v1/users
      def index
        @users = Rails.cache.fetch('users_all', expires_in: 12.hours) do
          User.includes(:jobs).to_a
        end
        render json: @users, each_serializer: UserSerializer
      end

      # GET /api/v1/users/1
      def show
        cached_user = Rails.cache.fetch("user/#{@user.id}-#{@user.updated_at}", expires_in: 12.hours) do
          User.includes(:jobs).find(@user.id) # Eager load jobs to avoid N+1 queries
        end
        render json: cached_user, serializer: UserSerializer
      end

      # POST /api/v1/users
      def create
        @user = User.new(user_params)

        if @user.save
          expire_cache
          render json: @user, status: :created
        else
          render json: { errors: @user.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # PATCH/PUT /api/v1/users/1
      def update
        if @user.update(user_params)
          expire_cache
          render json: @user
        else
          render json: { errors: @user.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # DELETE /api/v1/users/1
      def destroy
        @user.destroy
        expire_cache
        head :no_content
      end

      private

      def set_user
        @user = User.find(params[:id])
      end

      def user_params
        params.require(:user).permit(:name, :email, :phone)
      end

      def expire_cache
        Rails.cache.delete('users_all')
        Rails.cache.delete("user/#{@user.id}-#{@user.updated_at}") if @user
      end
    end
  end
end
