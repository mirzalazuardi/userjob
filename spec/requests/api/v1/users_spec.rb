require 'rails_helper'

RSpec.describe 'Users API', type: :request do
  before { User.destroy_all }
  let!(:users) { create_list(:user, 30) }
  let(:user_id) { users.first.id }

  # GET /api/v1/users
  describe 'GET /api/v1/users' do
    before { get '/api/v1/users' }

    it 'returns users' do
      expect(json).not_to be_empty
      expect(json['meta']['total_entries']).to eq(30)
    end

    it 'returns status code 200' do
      expect(response).to have_http_status(200)
    end
  end

  # GET /api/v1/users/:id
  describe 'GET /api/v1/users/:id' do
    before { get "/api/v1/users/#{user_id}" }

    context 'when the record exists' do
      it 'returns the user' do
        expect(json).not_to be_empty
        expect(json['id']).to eq(user_id)
      end

      it 'returns status code 200' do
        expect(response).to have_http_status(200)
      end
    end

    context 'when the record does not exist' do
      let(:user_id) { User.last.id + 1 }

      it 'returns status code 404' do
        expect(response).to have_http_status(404)
      end

      it 'returns a not found message' do
        expect(json['error']).to match(/Record not found/)
      end
    end
  end

  # POST /api/v1/users
  describe 'POST /api/v1/users' do
    let(:valid_attributes) { {name: 'Mirzalazuardi', email: 'imirzalazuardi@mail.com', phone: '1234567890' } }

    context 'when the request is valid' do
      before { post '/api/v1/users', params: { user: valid_attributes } }

      it 'creates a user' do
        expect(json['name']).to eq('Mirzalazuardi')
      end

      it 'returns status code 201' do
        expect(response).to have_http_status(201)
      end
    end

    context 'when the request is invalid' do
      before { post '/api/v1/users', params: { user: {name: 'Foobar'} } }

      it 'returns status code 422' do
        expect(response).to have_http_status(422)
      end

      it 'returns a validation failure message' do
        expect(json['errors']).to include("Email can't be blank")
      end
    end
  end

  # PUT /api/v1/users/:id
  describe 'PUT /api/v1/users/:id' do
    let(:valid_attributes) { { name: 'Hermawan' } }
    let(:invalid_attributes) { { email: nil } }

    context 'when the record exists' do
      before { put "/api/v1/users/#{user_id}", params: { user: valid_attributes }}

      it 'updates the record' do
        expect(json['name']).to eq 'Hermawan'
      end

      it 'returns status code 200' do
        expect(response).to have_http_status(200)
      end
    end

    context 'when the request is invalid' do
      before { put "/api/v1/users/#{user_id}", params: {user: invalid_attributes}} 

      it 'returns status code 422' do
        expect(response).to have_http_status(422)
      end

      it 'returns a validation failure message' do
        expect(json['errors']).to include("Email can't be blank")
      end
    end
  end

  # DELETE /api/v1/users/:id
  describe 'DELETE /api/v1/users/:id' do
    before { delete "/api/v1/users/#{user_id}" }

    it 'returns status code 204' do
      expect(response).to have_http_status(204)
    end
  end
end
