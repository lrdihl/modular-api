require 'rails_helper'

RSpec.describe "Webhooks API", type: :request do
  describe "POST /api/v1/webhooks/payments/:id/simulate" do
    let(:customer) { create(:user, role: "customer") }
    let!(:order)   { create_order_for(customer) }
    let!(:payment) do
      Payments::Infrastructure::Repositories::PaymentRepository.new.save(
        Payments::Domain::Entities::Payment.new(
          id:       SecureRandom.uuid,
          order_id: order.id,
          amount:   "99.90"
        )
      )
    end

    it "simula pagamento aprovado" do
      post "/api/v1/webhooks/payments/#{payment.id}/simulate",
        params:  { status: "paid" },
        as:      :json

      expect(response).to have_http_status(:ok)
      expect(json_body["data"]["status"]).to eq("paid")
    end

    it "simula pagamento recusado" do
      post "/api/v1/webhooks/payments/#{payment.id}/simulate",
        params:  { status: "failed" },
        as:      :json

      expect(response).to have_http_status(:ok)
      expect(json_body["data"]["status"]).to eq("failed")
    end

    it "retorna 404 para payment inexistente" do
      post "/api/v1/webhooks/payments/#{SecureRandom.uuid}/simulate",
        params:  { status: "paid" },
        as:      :json

      expect(response).to have_http_status(:not_found)
    end

    it "retorna 422 para status inválido" do
      post "/api/v1/webhooks/payments/#{payment.id}/simulate",
        params:  { status: "invalido" },
        as:      :json

      expect(response).to have_http_status(:unprocessable_content)
    end
  end
end