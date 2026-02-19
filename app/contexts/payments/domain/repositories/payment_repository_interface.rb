module Payments
  module Domain
    module Repositories
      module PaymentRepositoryInterface
        def find_by_id(id)           = raise NotImplementedError
        def find_by_order_id(order_id) = raise NotImplementedError
        def save(payment)            = raise NotImplementedError
      end
    end
  end
end