module Orders
  module Domain
    module Errors
      class InvalidTransition < StandardError; end
      class OrderNotFound < StandardError; end
      class InvalidOrder < StandardError; end
    end
  end
end
