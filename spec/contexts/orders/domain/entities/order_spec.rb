require 'rails_helper'

RSpec.describe Orders::Domain::Entities::Order do
  describe "#cancel" do
    context "quando status é pending" do
      subject { build_order(status: "pending") }
 
      it "retorna novo order com status cancelled" do
        result = subject.cancel
        expect(result.status.value).to eq("cancelled")
      end
 
      it "não muta o order original" do
        subject.cancel
        expect(subject.status.value).to eq("pending")
      end
    end
 
    context "quando status é delivered" do
      subject { build_order(status: "delivered") }
 
      it "lança InvalidTransition" do
        expect { subject.cancel }.to raise_error(Orders::Domain::Errors::InvalidTransition)
      end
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
 
  def build_order(status:)
    Orders::Domain::Entities::Order.new(
      id: SecureRandom.uuid, customer_id: SecureRandom.uuid,
      store_id: SecureRandom.uuid, status:, items: []
    )
  end
end
