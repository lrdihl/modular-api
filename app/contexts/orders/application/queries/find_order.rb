module Orders
  module Application
    module Queries
      class FindOrder
        include Dry::Monads[:result]

        def initialize(order_repository:, access_policy:)
          @order_repository = order_repository
          @access_policy    = access_policy
        end

        def call(order_id:, current_user:)
          order = @order_repository.find_by_id(order_id)
          return Failure(:order_not_found) unless order

          policy_result = @access_policy.can_view?(current_user, order)
          return Failure(:forbidden) unless policy_result.success?

          Success(order)
        end
      end
    end
  end
end