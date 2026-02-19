module Payments
  module Infrastructure
    module Persistence
      class PaymentRecord < ApplicationRecord
        self.table_name = "payments"

        validates :order_id, presence: true
        validates :amount,   numericality: { greater_than: 0 }
        validates :status,   inclusion: { in: %w[pending paid failed] }
      end
    end
  end
end