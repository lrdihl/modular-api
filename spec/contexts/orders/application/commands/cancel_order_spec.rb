require 'rails_helper'

RSpec.describe Orders::Application::Commands::CancelOrder do
  let(:order_repository) { instance_double(Orders::Infrastructure::Repositories::OrderRepository) }
  let(:access_policy)    { instance_double(Orders::Application::Policies::OrderAccessPolicy) }
  let(:command)          { described_class.new(order_repository:, access_policy:) }
 
  let(:current_user) { Identity::Application::CurrentUser.new(id: user_id, role: "customer", store_id: nil) }
  let(:user_id)  { SecureRandom.uuid }
  let(:order)    { build_pending_order(customer_id: user_id) }
 
  before do
    allow(order_repository).to receive(:find_by_id).with(order.id).and_return(order)
    allow(access_policy).to receive(:can_cancel?).and_return(Dry::Monads::Success())
    allow(order_repository).to receive(:save).and_return(order)
  end
 
  it "cancela o pedido com sucesso" do
    result = command.call(order_id: order.id, current_user:)
    expect(result).to be_success
  end
 
  context "quando policy nega acesso" do
    before { allow(access_policy).to receive(:can_cancel?).and_return(Dry::Monads::Failure(:forbidden)) }
 
    it "retorna Failure(:forbidden)" do
      result = command.call(order_id: order.id, current_user:)
      expect(result).to be_failure
      expect(result.failure).to eq(:forbidden)
    end
  end
end

