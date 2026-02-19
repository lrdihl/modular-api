module Orders
  module Application
    module Commands
      class CreateOrder
        include Dry::Monads[:result]

        def initialize(order_repository:, access_policy:, event_bus: EventBus)
          @order_repository = order_repository
          @access_policy    = access_policy
          @event_bus        = event_bus
        end

        def call(current_user:, store_id:, items:)
          policy_result = @access_policy.can_create?(current_user)
          return Failure(:forbidden) unless policy_result.success?
          return Failure(:empty_items) if items.empty?

          order_items = build_items(items)
          return order_items if order_items.failure?

          order = Domain::Entities::Order.new(
            id:          SecureRandom.uuid,
            customer_id: current_user.id,
            store_id:    store_id,
            status:      "pending",
            items:       order_items.value!
          )

          @order_repository.save(order)

          @event_bus.publish(Domain::Events::OrderCreated.new(
            order_id:    order.id,
            amount:      order.total.amount,
            customer_id: order.customer_id
          ))

          Success(order)
        rescue ArgumentError
          Failure(:invalid_data)
        end

        private

        def build_items(raw_items)
          items = raw_items.map do |item|
            Domain::Entities::OrderItem.new(
              id:           SecureRandom.uuid,
              product_id:   item[:product_id],
              product_name: item[:product_name],
              quantity:     item[:quantity],
              unit_price:   item[:unit_price]
            )
          end
          Success(items)
        rescue ArgumentError
          Failure(:invalid_item)
        end
      end
    end
  end
end