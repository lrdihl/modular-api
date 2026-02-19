module Orders
  module Domain
    module ValueObjects
      class OrderStatus
        TRANSITIONS = {
          "pending"   => %w[confirmed cancelled],
          "confirmed" => %w[shipped cancelled],
          "shipped"   => %w[delivered],
          "delivered" => [],
          "cancelled" => [],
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

        def cancellable? = TRANSITIONS[value].include?("cancelled")
        def pending?     = value == "pending"
        def confirmed?   = value == "confirmed"
        def shipped?     = value == "shipped"
        def delivered?   = value == "delivered"
        def cancelled?   = value == "cancelled"

        def ==(other)
          other.is_a?(OrderStatus) && value == other.value
        end

        def to_s = value
      end
    end
  end
end
