require 'rails_helper'

RSpec.describe Orders::Application::Policies::OrderAccessPolicy do
  let(:policy)      { described_class.new }
  let(:customer_id) { SecureRandom.uuid }
  let(:store_id)    { SecureRandom.uuid }

  let(:order) do
    build_pending_order(customer_id: customer_id, store_id: store_id)
  end

  def current_user(role:, id: SecureRandom.uuid, store_id: nil)
    Identity::Application::CurrentUser.new(id:, role:, store_id:)
  end

  describe "#can_create?" do
    it "permite customer" do
      result = policy.can_create?(current_user(role: "customer"))
      expect(result).to be_success
    end

    it "permite admin" do
      result = policy.can_create?(current_user(role: "admin"))
      expect(result).to be_success
    end

    it "nega seller" do
      result = policy.can_create?(current_user(role: "seller"))
      expect(result).to be_failure
      expect(result.failure).to eq(:forbidden)
    end
  end

  describe "#can_view?" do
    it "permite admin ver qualquer pedido" do
      result = policy.can_view?(current_user(role: "admin"), order)
      expect(result).to be_success
    end

    it "permite customer ver seu próprio pedido" do
      user = current_user(role: "customer", id: customer_id)
      expect(policy.can_view?(user, order)).to be_success
    end

    it "nega customer ver pedido de outro" do
      user = current_user(role: "customer", id: SecureRandom.uuid)
      expect(policy.can_view?(user, order)).to be_failure
    end

    it "permite seller ver pedido da sua loja" do
      user = current_user(role: "seller", store_id: store_id)
      expect(policy.can_view?(user, order)).to be_success
    end

    it "nega seller ver pedido de outra loja" do
      user = current_user(role: "seller", store_id: SecureRandom.uuid)
      expect(policy.can_view?(user, order)).to be_failure
    end
  end

  describe "#can_cancel?" do
    it "permite admin cancelar qualquer pedido" do
      result = policy.can_cancel?(current_user(role: "admin"), order)
      expect(result).to be_success
    end

    it "permite customer cancelar seu próprio pedido" do
      user = current_user(role: "customer", id: customer_id)
      expect(policy.can_cancel?(user, order)).to be_success
    end

    it "nega customer cancelar pedido de outro" do
      user = current_user(role: "customer", id: SecureRandom.uuid)
      expect(policy.can_cancel?(user, order)).to be_failure
    end

    it "permite seller cancelar pedido da sua loja" do
      user = current_user(role: "seller", store_id: store_id)
      expect(policy.can_cancel?(user, order)).to be_success
    end

    it "nega seller cancelar pedido de outra loja" do
      user = current_user(role: "seller", store_id: SecureRandom.uuid)
      expect(policy.can_cancel?(user, order)).to be_failure
    end
  end

  describe "#can_list?" do
    it "permite admin" do
      expect(policy.can_list?(current_user(role: "admin"))).to be_success
    end

    it "permite customer" do
      expect(policy.can_list?(current_user(role: "customer"))).to be_success
    end

    it "permite seller" do
      expect(policy.can_list?(current_user(role: "seller"))).to be_success
    end
  end
end