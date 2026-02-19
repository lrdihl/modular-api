module Orders
  module Infrastructure
    module Persistence
      class OrderItemRecord < ApplicationRecord
        self.table_name = "order_items"

        belongs_to :order_record,
                   class_name: "Orders::Infrastructure::Persistence::OrderRecord",
                   foreign_key: :order_id

        validates :product_id,   presence: true
        validates :product_name, presence: true
        validates :quantity,     numericality: { greater_than: 0 }
        validates :unit_price,   numericality: { greater_than_or_equal_to: 0 }
      end
    end
  end
end