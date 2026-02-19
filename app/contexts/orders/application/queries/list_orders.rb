module Orders
  module Application
    module Queries
      class ListOrders
        include Dry::Monads[:result]

        def initialize(order_repository:, access_policy:)
          @order_repository = order_repository
          @access_policy    = access_policy
        end

        def call(current_user:)
          policy_result = @access_policy.can_list?(current_user)
          return Failure(:forbidden) unless policy_result.success?

          orders = fetch_orders(current_user)
          Success(orders)
        end

        private

        def fetch_orders(current_user)
          if current_user.admin?
            @order_repository.all
          elsif current_user.customer?
            @order_repository.find_by_customer_id(current_user.id)
          elsif current_user.seller?
            @order_repository.find_by_store_id(current_user.store_id)
          else
            []
          end
        end
      end
    end
  end
end