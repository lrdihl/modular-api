module Orders
  module Domain
    module Entities
      class Order
        attr_reader :id, :customer_id, :store_id, :status, :items, :created_at

        def initialize(id:, customer_id:, store_id:, status:, items:, created_at: Time.current)
          @id          = id
          @customer_id = customer_id
          @store_id    = store_id
          @status      = ValueObjects::OrderStatus.new(status)
          @items       = items.freeze
          @created_at  = created_at
          freeze
        end

        def cancel
          raise Errors::InvalidTransition, "Cannot cancel order with status: #{status.value}" unless status.cancellable?

          copy_with(status: "cancelled")
        end

        def confirm
          raise Errors::InvalidTransition, "Cannot confirm order with status: #{status.value}" unless status.can_transition_to?("confirmed")

          copy_with(status: "confirmed")
        end

        def total
          items.sum(ValueObjects::Money.new(0)) { |item| item.subtotal }
        end

        def owned_by_customer?(customer_id)
          @customer_id == customer_id
        end

        def owned_by_store?(store_id)
          @store_id == store_id
        end

        private

        def copy_with(overrides)
          self.class.new(
            id:          id,
            customer_id: customer_id,
            store_id:    store_id,
            status:      status.value,
            items:       items,
            created_at:  created_at,
            **overrides
          )
        end
      end
    end
  end
end
