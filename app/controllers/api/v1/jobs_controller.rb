module Api
  module V1
    class JobsController < BaseController
      before_action :set_job, only: [:show, :update, :destroy]

      # GET /api/v1/jobs
      def index
        job_process

        render json: {
          jobs: @jobs,
          meta: {
            current_page: @jobs.current_page,
            total_pages: @jobs.total_pages,
            total_entries: @jobs.total_entries
          }
        }, each_serializer: JobSerializer
      end

      # GET /api/v1/jobs/1
      def show
        attrs = ["job/#{@job.id}-#{@job.updated_at}", {expires_in: 12.hours}]
        cached_job = Rails.cache.fetch(attrs) do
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
        Rails.cache.delete_matched("jobs_search_*")
        Rails.cache.delete_matched("all_jobs_page_*")
        Rails.cache.delete("job/#{@job.id}-#{@job.updated_at}") if @job
      end

      def job_process
        if params[:q].blank?
          attrs = ["all_jobs_page_#{params[:page]}", {expires_in: 12.hours}]
          @jobs = Rails.cache.fetch(*attrs) do
            Job.includes(:user).paginate(page: params[:page], per_page: 10)
          end
        else
          @q = Job.ransack(params[:q])
          attrs = ["jobs_search_#{params[:q]}_page_#{params[:page]}", {expires_in: 12.hours}]
          @jobs = Rails.cache.fetch(*attrs) do
            @q.result(distinct: true).includes(:user)
              .paginate(page: params[:page], per_page: 10)
          end
        end
      end
    end
  end
end
