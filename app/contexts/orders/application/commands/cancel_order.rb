module Orders
  module Application
    module Commands
      class CancelOrder
        include Dry::Monads[:result]

        def initialize(order_repository:, access_policy:)
          @order_repository = order_repository
          @access_policy    = access_policy
        end

        def call(order_id:, current_user:)
          order = @order_repository.find_by_id(order_id)
          return Failure(:order_not_found) unless order

          policy_result = @access_policy.can_cancel?(current_user, order)
          return Failure(:forbidden) unless policy_result.success?

          cancelled_order = order.cancel
          @order_repository.save(cancelled_order)
          Success(cancelled_order)
        rescue Domain::Errors::InvalidTransition
          Failure(:invalid_transition)
        end
      end
    end
  end
end
