module Orders
  module Domain
    module ValueObjects
      class Money
        attr_reader :amount, :currency

        def initialize(amount, currency = "BRL")
          raise ArgumentError, "Amount must be numeric" unless amount.is_a?(Numeric)
          raise ArgumentError, "Amount cannot be negative" if amount.negative?

          @amount   = amount.to_d
          @currency = currency.to_s.upcase
          freeze
        end

        def +(other)
          assert_same_currency!(other)
          Money.new(amount + other.amount, currency)
        end

        def ==(other)
          other.is_a?(Money) && amount == other.amount && currency == other.currency
        end

        def to_s = "#{currency} #{format('%.2f', amount)}"

        private

        def assert_same_currency!(other)
          raise ArgumentError, "Currency mismatch: #{currency} vs #{other.currency}" unless currency == other.currency
        end
      end
    end
  end
end
