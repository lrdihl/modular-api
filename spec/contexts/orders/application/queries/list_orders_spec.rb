require 'rails_helper'

RSpec.describe Orders::Application::Queries::ListOrders do
  let(:order_repository) { instance_double(Orders::Infrastructure::Repositories::OrderRepository) }
  let(:access_policy)    { instance_double(Orders::Application::Policies::OrderAccessPolicy) }
  let(:query)            { described_class.new(order_repository:, access_policy:) }

  let(:user_id)  { SecureRandom.uuid }
  let(:store_id) { SecureRandom.uuid }
  let(:orders)   { [build_pending_order(customer_id: user_id)] }

  before do
    allow(access_policy).to receive(:can_list?).and_return(Dry::Monads::Success())
  end

  describe "#call" do
    context "quando current_user é customer" do
      let(:current_user) { Identity::Application::CurrentUser.new(id: user_id, role: "customer", store_id: nil) }

      it "busca pedidos pelo customer_id" do
        expect(order_repository).to receive(:find_by_customer_id).with(user_id).and_return(orders)
        result = query.call(current_user:)
        expect(result).to be_success
        expect(result.value!).to eq(orders)
      end
    end

    context "quando current_user é seller" do
      let(:current_user) { Identity::Application::CurrentUser.new(id: user_id, role: "seller", store_id: store_id) }

      it "busca pedidos pelo store_id" do
        expect(order_repository).to receive(:find_by_store_id).with(store_id).and_return(orders)
        result = query.call(current_user:)
        expect(result).to be_success
        expect(result.value!).to eq(orders)
      end
    end

    context "quando current_user é admin" do
      let(:current_user) { Identity::Application::CurrentUser.new(id: user_id, role: "admin", store_id: nil) }

      it "busca todos os pedidos" do
        expect(order_repository).to receive(:all).and_return(orders)
        result = query.call(current_user:)
        expect(result).to be_success
        expect(result.value!).to eq(orders)
      end
    end

    context "quando policy nega acesso" do
      let(:current_user) { Identity::Application::CurrentUser.new(id: user_id, role: "customer", store_id: nil) }

      before do
        allow(access_policy).to receive(:can_list?).and_return(Dry::Monads::Failure(:forbidden))
      end

      it "retorna Failure(:forbidden)" do
        result = query.call(current_user:)
        expect(result).to be_failure
        expect(result.failure).to eq(:forbidden)
      end

      it "não consulta o repositório" do
        expect(order_repository).not_to receive(:find_by_customer_id)
        expect(order_repository).not_to receive(:all)
        query.call(current_user:)
      end
    end
  end
end