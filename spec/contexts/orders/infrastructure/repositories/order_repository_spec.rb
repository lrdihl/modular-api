require 'rails_helper'

RSpec.describe Orders::Infrastructure::Repositories::OrderRepository, type: :repository do
  let(:repo) { described_class.new }
 
  describe "#save + #find_by_id" do
    it "persiste e recupera um order" do
      order = build_domain_order
      repo.save(order)
 
      found = repo.find_by_id(order.id)
      expect(found.id).to eq(order.id)
      expect(found.status.value).to eq("pending")
    end
  end
end

