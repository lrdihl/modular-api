module Payments
  module Domain
    module Events
      class PaymentFailed < BaseEvent
        def payment_id = payload[:payment_id]
        def order_id   = payload[:order_id]
        def reason     = payload[:reason]
      end
    end
  end
end