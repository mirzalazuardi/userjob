module Api
  module V1
    class JobsController < BaseController
      before_action :set_job, only: [:show, :update, :destroy]

      # GET /api/v1/jobs
      def index
        if params[:user_id]
          @jobs = Rails.cache.fetch("user_jobs/#{params[:user_id]}", expires_in: 12.hours) do
            Job.includes(:user).where(user_id: params[:user_id]).to_a
          end
        else
          @jobs = Rails.cache.fetch('all_jobs', expires_in: 12.hours) do
            Job.includes(:user).to_a
          end
        end
        render json: @jobs, each_serializer: JobSerializer
      end

      # GET /api/v1/jobs/1
      def show
        cached_job = Rails.cache.fetch("job/#{@job.id}-#{@job.updated_at}", expires_in: 12.hours) do
          Job.includes(:user).find(@job.id)
        end
        render json: cached_job, serializer: JobSerializer
      end

      # POST /api/v1/jobs
      def create
        @job = Job.new(job_params)

        if @job.save
          expire_cache
          render json: @job, status: :created
        else
          render json: { errors: @job.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # PATCH/PUT /api/v1/jobs/1
      def update
        if @job.update(job_params)
          expire_cache
          render json: @job, serializer: JobSerializer
        else
          render json: { errors: @job.errors.full_messages }, status: :unprocessable_entity
        end
      end

      # DELETE /api/v1/jobs/1
      def destroy
        @job.destroy
        expire_cache
        head :no_content
      end

      private

      def set_job
        @job = Job.find(params[:id])
      end

      def job_params
        params.require(:job).permit(:title, :description, :status, :user_id)
      end

      def expire_cache
        Rails.cache.delete('all_jobs') # Clear the global jobs cache
        Rails.cache.delete("user_jobs/#{@job.user_id}") if @job # Clear user-specific jobs cache
        Rails.cache.delete("job/#{@job.id}-#{@job.updated_at}") if @job # Clear job-specific cache
      end
    end
  end
end
