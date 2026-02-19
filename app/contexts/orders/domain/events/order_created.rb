module Orders
  module Domain
    module Events
      class OrderCreated < BaseEvent
        def order_id   = payload[:order_id]
        def amount     = payload[:amount]
        def customer_id = payload[:customer_id]
      end
    end
  end
end