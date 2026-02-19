module Orders
  module Application
    module Policies
      class OrderAccessPolicy
        include Dry::Monads[:result]

        def can_view?(current_user, order)
          return Success() if current_user.admin?
          return Success() if current_user.customer? && order.owned_by_customer?(current_user.id)
          return Success() if current_user.seller?   && order.owned_by_store?(current_user.store_id)

          Failure(:forbidden)
        end

        def can_cancel?(current_user, order)
          return Success() if current_user.admin?
          return Success() if current_user.customer? && order.owned_by_customer?(current_user.id)
          return Success() if current_user.seller?   && order.owned_by_store?(current_user.store_id)

          Failure(:forbidden)
        end

        def can_list?(current_user)
          return Success() if current_user.admin?
          return Success() if current_user.customer?
          return Success() if current_user.seller?

          Failure(:forbidden)
        end

        def can_create?(current_user)
          return Success() if current_user.customer?
          return Success() if current_user.admin?

          Failure(:forbidden)
        end
      end
    end
  end
end