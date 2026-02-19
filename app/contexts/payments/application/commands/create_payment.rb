module Payments
  module Application
    module Commands
      class CreatePayment
        include Dry::Monads[:result]

        def initialize(payment_repository:, event_bus: EventBus)
          @payment_repository = payment_repository
          @event_bus          = event_bus
        end

        def call(order_id:, amount:)
          payment = Domain::Entities::Payment.new(
            id:       SecureRandom.uuid,
            order_id: order_id,
            amount:   amount
          )

          @payment_repository.save(payment)
          Success(payment)
        end
      end
    end
  end
end