module Payments
  module Application
    module Handlers
      class PaymentProcessedHandler < ApplicationJob
        queue_as :default

        def perform(order_id:)
          repo  = Orders::Infrastructure::Repositories::OrderRepository.new
          order = repo.find_by_id(order_id)
          return unless order

          confirmed = order.confirm
          repo.save(confirmed)
        end
      end
    end
  end
end