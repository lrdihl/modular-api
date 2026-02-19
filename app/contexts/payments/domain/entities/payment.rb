module Payments
  module Domain
    module Entities
      class Payment
        attr_reader :id, :order_id, :status, :amount, :gateway_id, :created_at

        def initialize(id:, order_id:, amount:, status: "pending", gateway_id: nil, created_at: Time.current)
          @id         = id
          @order_id   = order_id
          @amount     = amount.to_d
          @status     = ValueObjects::PaymentStatus.new(status)
          @gateway_id = gateway_id
          @created_at = created_at
          freeze
        end

        def pay(gateway_id: nil)
          raise Errors::InvalidTransition, "Cannot pay from status: #{status.value}" unless status.can_transition_to?("paid")
          copy_with(status: "paid", gateway_id:)
        end

        def fail(reason: nil)
          raise Errors::InvalidTransition, "Cannot fail from status: #{status.value}" unless status.can_transition_to?("failed")
          copy_with(status: "failed")
        end

        private

        def copy_with(overrides)
          self.class.new(
            id:         id,
            order_id:   order_id,
            amount:     amount,
            status:     status.value,
            gateway_id: gateway_id,
            created_at: created_at,
            **overrides
          )
        end
      end
    end
  end
end