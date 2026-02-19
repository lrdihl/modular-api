require 'rails_helper'

RSpec.describe "Auth API", type: :request do
  describe "POST /api/v1/auth/login" do
    let!(:user) { create(:user, role: "customer") }

    it "retorna token com credenciais válidas" do
      post "/api/v1/auth/login",
        params:  { email: user.email, password: "password123" },
        as:      :json

      expect(response).to have_http_status(:ok)
      expect(json_body["data"]["token"]).to be_present
    end

    it "retorna 401 com senha errada" do
      post "/api/v1/auth/login",
        params:  { email: user.email, password: "errada" },
        as:      :json

      expect(response).to have_http_status(:unauthorized)
    end

    it "retorna 401 com email inexistente" do
      post "/api/v1/auth/login",
        params:  { email: "ghost@example.com", password: "password123" },
        as:      :json

      expect(response).to have_http_status(:unauthorized)
    end
  end
end