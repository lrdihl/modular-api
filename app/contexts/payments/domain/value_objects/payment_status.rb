module Payments
  module Domain
    module ValueObjects
      class PaymentStatus
        TRANSITIONS = {
          "pending"   => %w[paid failed],
          "paid"      => [],
          "failed"    => [],
        }.freeze

        attr_reader :value

        def initialize(value)
          raise ArgumentError, "Invalid status: #{value}" unless TRANSITIONS.key?(value.to_s)
          @value = value.to_s
          freeze
        end

        def can_transition_to?(new_status)
          TRANSITIONS[value].include?(new_status.to_s)
        end

        def pending? = value == "pending"
        def paid?    = value == "paid"
        def failed?  = value == "failed"
        def ==(other) = other.is_a?(PaymentStatus) && value == other.value
        def to_s = value
      end
    end
  end
end