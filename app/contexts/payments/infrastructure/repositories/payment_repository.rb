module Payments
  module Infrastructure
    module Repositories
      class PaymentRepository
        include Domain::Repositories::PaymentRepositoryInterface

        def find_by_id(id)
          record = Payments::Infrastructure::Persistence::PaymentRecord.find_by(id: id)
          return nil unless record
          map_to_domain(record)
        end

        def find_by_order_id(order_id)
          record = Payments::Infrastructure::Persistence::PaymentRecord.find_by(order_id: order_id)
          return nil unless record
          map_to_domain(record)
        end

        def save(payment)
          record = Payments::Infrastructure::Persistence::PaymentRecord.find_or_initialize_by(id: payment.id)
          record.assign_attributes(
            order_id:   payment.order_id,
            status:     payment.status.value,
            amount:     payment.amount,
            gateway_id: payment.gateway_id
          )
          record.save!
          payment
        end

        private

        def map_to_domain(record)
          Domain::Entities::Payment.new(
            id:         record.id,
            order_id:   record.order_id,
            amount:     record.amount,
            status:     record.status,
            gateway_id: record.gateway_id,
            created_at: record.created_at
          )
        end
      end
    end
  end
end