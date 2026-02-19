# spec/requests/api/v1/orders_spec.rb
require 'rails_helper'

RSpec.describe "Orders API", type: :request do
  let(:customer)       { create(:user, role: "customer") }
  let(:other_customer) { create(:user, role: "customer") }
  let(:seller)         { create(:user, role: "seller") }
  let(:admin)          { create(:user, role: "admin") }

  let(:customer_headers)       { auth_headers_for(customer) }
  let(:other_customer_headers) { auth_headers_for(other_customer) }
  let(:seller_headers)         { auth_headers_for(seller) }
  let(:admin_headers)          { auth_headers_for(admin) }

  # ─── POST /api/v1/orders ───────────────────────────────────────────
  describe "POST /api/v1/orders" do
    it "cria pedido com sucesso (customer)" do
      post "/api/v1/orders", params: valid_order_params, headers: customer_headers, as: :json
      expect(response).to have_http_status(:created)
      expect(json_body["data"]["status"]).to eq("pending")
    end

    it "retorna 403 se seller tentar criar pedido" do
      post "/api/v1/orders", params: valid_order_params, headers: seller_headers, as: :json
      expect(response).to have_http_status(:forbidden)
    end

    it "retorna 401 sem token" do
      post "/api/v1/orders", params: valid_order_params, as: :json
      expect(response).to have_http_status(:unauthorized)
    end

    it "retorna 401 com token inválido" do
      post "/api/v1/orders",
        params:  valid_order_params,
        headers: { "Authorization" => "Bearer token_invalido" },
        as:      :json
      expect(response).to have_http_status(:unauthorized)
    end

    it "retorna erro se items estiver vazio" do
      post "/api/v1/orders",
        params:  valid_order_params.merge(items: []),
        headers: customer_headers,
        as:      :json
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  # ─── GET /api/v1/orders ────────────────────────────────────────────
  describe "GET /api/v1/orders" do
    let!(:customer_order) { create_order_for(customer) }
    let!(:other_order)    { create_order_for(other_customer) }

    it "customer vê apenas seus próprios pedidos" do
      get "/api/v1/orders", headers: customer_headers
      expect(response).to have_http_status(:ok)
      ids = json_body["data"].map { |o| o["id"] }
      expect(ids).to include(customer_order.id)
      expect(ids).not_to include(other_order.id)
    end

    it "admin vê todos os pedidos" do
      get "/api/v1/orders", headers: admin_headers
      ids = json_body["data"].map { |o| o["id"] }
      expect(ids).to include(customer_order.id, other_order.id)
    end

    it "retorna 401 sem token" do
      get "/api/v1/orders"
      expect(response).to have_http_status(:unauthorized)
    end
  end

  # ─── GET /api/v1/orders/:id ────────────────────────────────────────
  describe "GET /api/v1/orders/:id" do
    let!(:order) { create_order_for(customer) }

    it "customer vê seu próprio pedido" do
      get "/api/v1/orders/#{order.id}", headers: customer_headers
      expect(response).to have_http_status(:ok)
      expect(json_body["data"]["id"]).to eq(order.id)
    end

    it "retorna 403 se customer tentar ver pedido de outro customer" do
      get "/api/v1/orders/#{order.id}", headers: other_customer_headers
      expect(response).to have_http_status(:forbidden)
    end

    it "admin pode ver qualquer pedido" do
      get "/api/v1/orders/#{order.id}", headers: admin_headers
      expect(response).to have_http_status(:ok)
    end

    it "retorna 404 para pedido inexistente" do
      get "/api/v1/orders/#{SecureRandom.uuid}", headers: admin_headers
      expect(response).to have_http_status(:not_found)
    end

    it "retorna 401 sem token" do
      get "/api/v1/orders/#{order.id}"
      expect(response).to have_http_status(:unauthorized)
    end
  end

  # ─── PATCH /api/v1/orders/:id/cancel ──────────────────────────────
  describe "PATCH /api/v1/orders/:id/cancel" do
    let!(:order) { create_order_for(customer) }

    it "customer cancela seu próprio pedido" do
      patch "/api/v1/orders/#{order.id}/cancel", headers: customer_headers
      expect(response).to have_http_status(:ok)
      expect(json_body["data"]["status"]).to eq("cancelled")
    end

    it "retorna 403 se customer tentar cancelar pedido de outro customer" do
      patch "/api/v1/orders/#{order.id}/cancel", headers: other_customer_headers
      expect(response).to have_http_status(:forbidden)
    end

    it "admin pode cancelar qualquer pedido" do
      patch "/api/v1/orders/#{order.id}/cancel", headers: admin_headers
      expect(response).to have_http_status(:ok)
    end

    it "retorna erro ao cancelar pedido já cancelado" do
      patch "/api/v1/orders/#{order.id}/cancel", headers: customer_headers
      patch "/api/v1/orders/#{order.id}/cancel", headers: customer_headers
      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "retorna 404 para pedido inexistente" do
      patch "/api/v1/orders/#{SecureRandom.uuid}/cancel", headers: customer_headers
      expect(response).to have_http_status(:not_found)
    end

    it "retorna 401 sem token" do
      patch "/api/v1/orders/#{order.id}/cancel"
      expect(response).to have_http_status(:unauthorized)
    end
  end
  
  describe "#confirm" do
    context "quando status é pending" do
      subject { build_pending_order(customer_id: SecureRandom.uuid) }

      it "retorna novo order com status confirmed" do
        result = subject.confirm
        expect(result.status.value).to eq("confirmed")
      end
    end

    context "quando status é cancelled" do
      subject { build_domain_order(status: "cancelled") }

      it "lança InvalidTransition" do
        expect { subject.confirm }.to raise_error(Orders::Domain::Errors::InvalidTransition)
      end
    end
  end
end