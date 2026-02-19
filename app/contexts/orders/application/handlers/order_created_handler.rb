module Orders
  module Application
    module Handlers
      class OrderCreatedHandler < ApplicationJob
        queue_as :default

        def perform(order_id:, amount:)
          Payments::Application::Commands::CreatePayment.new(
            payment_repository: Payments::Infrastructure::Repositories::PaymentRepository.new
          ).call(order_id: order_id, amount: amount)
        end
      end
    end
  end
end