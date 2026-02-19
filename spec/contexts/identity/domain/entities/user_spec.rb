require 'rails_helper'

RSpec.describe Identity::Domain::Entities::User do
  let(:hashed_password) { BCrypt::Password.create("secret123") }

  def build_user(role: "customer", active: true, store_id: nil)
    described_class.new(
      id:              SecureRandom.uuid,
      email:           "user@example.com",
      hashed_password: hashed_password,
      role:            role,
      active:          active,
      store_id:        store_id
    )
  end

  describe "#authenticate" do
    subject { build_user }

    it "retorna true com senha correta" do
      expect(subject.authenticate("secret123")).to be true
    end

    it "retorna false com senha errada" do
      expect(subject.authenticate("wrong")).to be false
    end
  end

  describe "#active?" do
    it "retorna true quando ativo" do
      expect(build_user(active: true)).to be_active
    end

    it "retorna false quando inativo" do
      expect(build_user(active: false)).not_to be_active
    end
  end

  describe "predicates de role" do
    it { expect(build_user(role: "admin")).to    be_admin }
    it { expect(build_user(role: "customer")).to be_customer }
    it { expect(build_user(role: "seller")).to   be_seller }

    it { expect(build_user(role: "customer")).not_to be_admin }
    it { expect(build_user(role: "admin")).not_to    be_customer }
    it { expect(build_user(role: "admin")).not_to    be_seller }
  end

  describe "#can_access_order?" do
    let(:order) do
      double("Order",
        customer_id: customer_id,
        store_id:    store_id
      )
    end
    let(:customer_id) { SecureRandom.uuid }
    let(:store_id)    { SecureRandom.uuid }

    context "quando é admin" do
      subject { build_user(role: "admin") }

      it "acessa qualquer pedido" do
        expect(subject.can_access_order?(order)).to be true
      end
    end

    context "quando é customer" do
      subject { build_user(role: "customer") }

      it "acessa seu próprio pedido" do
        allow(order).to receive(:customer_id).and_return(subject.id)
        expect(subject.can_access_order?(order)).to be true
      end

      it "não acessa pedido de outro customer" do
        expect(subject.can_access_order?(order)).to be false
      end
    end

    context "quando é seller" do
      subject { build_user(role: "seller", store_id: store_id) }

      it "acessa pedido da sua loja" do
        expect(subject.can_access_order?(order)).to be true
      end

      it "não acessa pedido de outra loja" do
        allow(order).to receive(:store_id).and_return(SecureRandom.uuid)
        expect(subject.can_access_order?(order)).to be false
      end
    end
  end

  describe "imutabilidade" do
    it "é frozen após inicialização" do
      expect(build_user).to be_frozen
    end
  end
end