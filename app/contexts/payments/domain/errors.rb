module Payments
  module Domain
    module Errors
      class InvalidTransition < StandardError; end
      class PaymentNotFound   < StandardError; end
    end
  end
end