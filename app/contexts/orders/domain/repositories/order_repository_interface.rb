module Orders
  module Domain
    module Repositories
      module OrderRepositoryInterface
        def find_by_id(id)                  = raise NotImplementedError
        def find_by_customer_id(customer_id) = raise NotImplementedError
        def find_by_store_id(store_id)       = raise NotImplementedError
        def all                              = raise NotImplementedError
        def save(order)                      = raise NotImplementedError
      end
    end
  end
end
