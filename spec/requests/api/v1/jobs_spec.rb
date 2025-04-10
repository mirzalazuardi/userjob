require 'rails_helper'

RSpec.describe 'Jobs API', type: :request do
  let!(:user) { create(:user) }
  let!(:jobs) { create_list(:job, 5, user: user) }
  let(:user_id) { user.id }
  let(:job_id) { jobs.first.id }

  # GET /api/v1/jobs
  describe 'GET /api/v1/jobs' do
    context 'when fetching all jobs' do
      before { get '/api/v1/jobs' }

      it 'returns all jobs' do
        expect(json.size).to eq(5)
        expect(response).to have_http_status(:ok)
      end
    end

    context 'when fetching jobs by user_id' do
      before { get "/api/v1/jobs?user_id=#{user_id}" }

      it 'returns jobs for the specified user' do
        expect(json.size).to eq(5)
        expect(response).to have_http_status(:ok)
      end
    end
  end

  # GET /api/v1/jobs/:id
  describe 'GET /api/v1/jobs/:id' do
    before { get "/api/v1/jobs/#{job_id}" }

    context 'when the job exists' do
      it 'returns the job' do
        expect(json['id']).to eq(job_id)
        expect(response).to have_http_status(:ok)
      end
    end

    context 'when the job does not exist' do
      let(:job_id) { 0 }

      it 'returns a not found message' do
        expect(json['error']).to match(/Record not found/)
        expect(response).to have_http_status(:not_found)
      end
    end
  end

  # POST /api/v1/jobs
  describe 'POST /api/v1/jobs' do
    let(:valid_attributes) { { title: 'New Job', description: 'Job Description', status: 'pending', user_id: user_id } }

    context 'when the request is valid' do
      before { post '/api/v1/jobs', params: { job: valid_attributes } }

      it 'creates a job' do
        expect(json['title']).to eq('New Job')
        expect(response).to have_http_status(:created)
      end
    end

    context 'when the request is invalid' do
      before { post '/api/v1/jobs', params: { job: { title: nil, description: 'Job Description', status: 'pending', user_id: user_id } } }

      it 'returns a validation failure message' do
        expect(json['errors'].include?("Title can't be blank")).to eq true
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end

  # PUT /api/v1/jobs/:id
  describe 'PUT /api/v1/jobs/:id' do
    let(:valid_attributes) { { title: 'Updated Job' } }

    context 'when the job exists' do
      before { put "/api/v1/jobs/#{job_id}", params: { job: valid_attributes } }

      it 'updates the job' do
        expect(json['title']).to eq 'Updated Job'
        expect(response).to have_http_status(200)
      end
    end

    context 'when the job does not exist' do
      let(:job_id) { 0 }

      before { put "/api/v1/jobs/#{job_id}", params: { job: valid_attributes } }

      it 'returns a not found message' do
        expect(json['error']).to match(/Record not found/)
        expect(response).to have_http_status(:not_found)
      end
    end
  end

  # DELETE /api/v1/jobs/:id
  describe 'DELETE /api/v1/jobs/:id' do
    context 'when the job exists' do
      before { delete "/api/v1/jobs/#{job_id}" }

      it 'deletes the job' do
        expect(response.body).to be_empty
        expect(response).to have_http_status(:no_content)
      end
    end

    context 'when the job does not exist' do
      let(:job_id) { 0 }

      before { delete "/api/v1/jobs/#{job_id}" }

      it 'returns a not found message' do
        expect(json['error']).to match(/Record not found/)
        expect(response).to have_http_status(:not_found)
      end
    end
  end
end
