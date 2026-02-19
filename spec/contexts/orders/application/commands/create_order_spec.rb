require 'rails_helper'

RSpec.describe Orders::Application::Commands::CreateOrder do
  let(:order_repository) { instance_double(Orders::Infrastructure::Repositories::OrderRepository) }
  let(:access_policy)    { instance_double(Orders::Application::Policies::OrderAccessPolicy) }
  let(:command)          { described_class.new(order_repository:, access_policy:) }

  let(:user_id)      { SecureRandom.uuid }
  let(:store_id)     { SecureRandom.uuid }
  let(:current_user) { Identity::Application::CurrentUser.new(id: user_id, role: "customer", store_id: nil) }
  let(:valid_items)  do
    [{ product_id: SecureRandom.uuid, product_name: "Produto", quantity: 2, unit_price: "19.90" }]
  end

  before do
    allow(access_policy).to receive(:can_create?).and_return(Dry::Monads::Success())
    allow(order_repository).to receive(:save) { |order| order }
  end

  describe "#call" do
    context "com dados válidos" do
      it "retorna Success com o order criado" do
        result = command.call(current_user:, store_id:, items: valid_items)
        expect(result).to be_success
      end

      it "cria order com status pending" do
        result = command.call(current_user:, store_id:, items: valid_items)
        expect(result.value!.status.value).to eq("pending")
      end

      it "atribui o customer_id do current_user" do
        result = command.call(current_user:, store_id:, items: valid_items)
        expect(result.value!.customer_id).to eq(user_id)
      end

      it "persiste o order no repositório" do
        expect(order_repository).to receive(:save)
        command.call(current_user:, store_id:, items: valid_items)
      end
    end

    context "quando items está vazio" do
      it "retorna Failure(:empty_items)" do
        result = command.call(current_user:, store_id:, items: [])
        expect(result).to be_failure
        expect(result.failure).to eq(:empty_items)
      end

      it "não persiste nada" do
        expect(order_repository).not_to receive(:save)
        command.call(current_user:, store_id:, items: [])
      end
    end

    context "quando item tem dados inválidos" do
      it "retorna Failure(:invalid_item) para quantity negativa" do
        result = command.call(
          current_user:,
          store_id:,
          items: [{ product_id: "1", product_name: "X", quantity: -1, unit_price: "10.0" }]
        )
        expect(result).to be_failure
        expect(result.failure).to eq(:invalid_item)
      end

      it "retorna Failure(:invalid_item) para unit_price negativo" do
        result = command.call(
          current_user:,
          store_id:,
          items: [{ product_id: "1", product_name: "X", quantity: 1, unit_price: "-5.0" }]
        )
        expect(result).to be_failure
        expect(result.failure).to eq(:invalid_item)
      end
    end

    context "quando policy nega acesso" do
      before { allow(access_policy).to receive(:can_create?).and_return(Dry::Monads::Failure(:forbidden)) }

      it "retorna Failure(:forbidden)" do
        result = command.call(current_user:, store_id:, items: valid_items)
        expect(result).to be_failure
        expect(result.failure).to eq(:forbidden)
      end

      it "não persiste nada" do
        expect(order_repository).not_to receive(:save)
        command.call(current_user:, store_id:, items: valid_items)
      end
    end
  end
end