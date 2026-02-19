module Orders
  module Infrastructure
    module Persistence
      class OrderRecord < ApplicationRecord
        self.table_name = "orders"

        has_many :order_item_records,
                 class_name: "Orders::Infrastructure::Persistence::OrderItemRecord",
                 foreign_key: :order_id,
                 dependent: :destroy

        validates :customer_id, presence: true
        validates :store_id,    presence: true
        validates :status,      inclusion: { in: %w[pending confirmed shipped delivered cancelled] }
      end
    end
  end
end