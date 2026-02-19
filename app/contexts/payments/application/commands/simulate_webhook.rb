module Payments
  module Application
    module Commands
      class SimulateWebhook
        include Dry::Monads[:result]

        def initialize(payment_repository:, event_bus: EventBus)
          @payment_repository = payment_repository
          @event_bus          = event_bus
        end

        def call(payment_id:, status:)
          payment = @payment_repository.find_by_id(payment_id)
          return Failure(:payment_not_found) unless payment

          case status
          when "paid"
            updated = payment.pay(gateway_id: "simulated_#{SecureRandom.hex(6)}")
            @payment_repository.save(updated)
            @event_bus.publish(Domain::Events::PaymentProcessed.new(
              payment_id: updated.id,
              order_id:   updated.order_id,
              amount:     updated.amount
            ))
            Success(updated)
          when "failed"
            updated = payment.fail
            @payment_repository.save(updated)
            @event_bus.publish(Domain::Events::PaymentFailed.new(
              payment_id: updated.id,
              order_id:   updated.order_id,
              reason:     "Simulated failure"
            ))
            Success(updated)
          else
            Failure(:invalid_status)
          end
        rescue Domain::Errors::InvalidTransition
          Failure(:invalid_transition)
        end
      end
    end
  end
end