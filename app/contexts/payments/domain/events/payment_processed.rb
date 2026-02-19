module Payments
  module Domain
    module Events
      class PaymentProcessed < BaseEvent
        def payment_id = payload[:payment_id]
        def order_id   = payload[:order_id]
        def amount     = payload[:amount]
      end
    end
  end
end