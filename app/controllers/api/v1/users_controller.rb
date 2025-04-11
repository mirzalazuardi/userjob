module Api
  module V1
    class UsersController < BaseController
      before_action :set_user, only: [:show, :update, :destroy]

      # GET /api/v1/users
      def index
        user_process

        render json: {
          users: @users,
          meta: {
            current_page: @users.current_page,
            total_pages: @users.total_pages,
            total_entries: @users.total_entries
          }
        }, each_serializer: UserSerializer
      end

      # GET /api/v1/users/1
      def show
        attrs = ["user/#{@user.id}-#{@user.updated_at}", {expires_in: 12.hours}]
        cached_user = Rails.cache.fetch(*attrs) do
          User.includes(:jobs).find(@user.id)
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
          render json: @user, serializer: UserSerializer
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
        Rails.cache.delete_matched("users_search_*")
        Rails.cache.delete_matched("all_users_page_*")
        Rails.cache.delete("user/#{@user.id}-#{@user.updated_at}") if @user
      end

      def user_process
        if params[:q].blank?
          attrs = ["all_users_page_#{params[:page]}", {expires_in: 11.hours}]
          @users = Rails.cache.fetch(*attrs) do
            User.includes(:jobs).paginate(page: params[:page], per_page: 9)
          end
        else
          @q = User.ransack(params[:q])
          attrs = ["users_search_#{params[:q]}_page_#{params[:page]}", {expires_in: 12.hours}]
          @users = Rails.cache.fetch(*attrs) do
            @q.result(distinct: true).includes(:user)
              .paginate(page: params[:page], per_page: 10)
          end
        end
      end
    end
  end
end
