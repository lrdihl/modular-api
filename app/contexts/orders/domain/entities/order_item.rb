module Orders
  module Domain
    module Entities
      class OrderItem
        attr_reader :id, :product_id, :product_name, :quantity, :unit_price

        def initialize(id:, product_id:, product_name:, quantity:, unit_price:)
          raise ArgumentError, "Quantity must be positive" unless quantity.to_i.positive?
          raise ArgumentError, "Unit price cannot be negative" if unit_price.to_d.negative?

          @id           = id
          @product_id   = product_id
          @product_name = product_name
          @quantity     = quantity.to_i
          @unit_price   = unit_price.to_d
          freeze
        end

        def subtotal
          ValueObjects::Money.new(quantity * unit_price)
        end
      end
    end
  end
end