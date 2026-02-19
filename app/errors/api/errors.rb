module Api
  module Errors
    class Unauthorized < StandardError; end
    class Forbidden < StandardError; end
    class NotFound < StandardError; end
    class UnprocessableEntity < StandardError; end
  end
end