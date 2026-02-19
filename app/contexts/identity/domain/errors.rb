module Identity
  module Domain
    module Errors
      class TokenExpired < StandardError; end
      class TokenInvalid < StandardError; end
      class AccountInactive < StandardError; end
      class InvalidTransition < StandardError; end
    end
  end
end