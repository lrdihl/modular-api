module Orders
  module Infrastructure
    module Repositories
      class OrderRepository
        include Domain::Repositories::OrderRepositoryInterface

        def find_by_id(id)
          record = order_record_with_items.find_by(id: id)
          return nil unless record

          map_to_domain(record)
        end

        def find_by_customer_id(customer_id)
          order_record_with_items
            .where(customer_id: customer_id)
            .order(created_at: :desc)
            .map { |r| map_to_domain(r) }
        end

        def find_by_store_id(store_id)
          order_record_with_items
            .where(store_id: store_id)
            .order(created_at: :desc)
            .map { |r| map_to_domain(r) }
        end

        def all
          order_record_with_items
            .order(created_at: :desc)
            .map { |r| map_to_domain(r) }
        end

        def save(order)
          record = Orders::Infrastructure::Persistence::OrderRecord.find_or_initialize_by(id: order.id)
          record.assign_attributes(map_to_persistence(order))
          record.save!

          sync_items(record, order.items)
          order
        end

        private

        def order_record_with_items
          Orders::Infrastructure::Persistence::OrderRecord.includes(:order_item_records)
        end

        def map_to_domain(record)
          items = record.order_item_records.map do |item_record|
            Domain::Entities::OrderItem.new(
              id:           item_record.id,
              product_id:   item_record.product_id,
              product_name: item_record.product_name,
              quantity:     item_record.quantity,
              unit_price:   item_record.unit_price
            )
          end

          Domain::Entities::Order.new(
            id:          record.id,
            customer_id: record.customer_id,
            store_id:    record.store_id,
            status:      record.status,
            items:       items,
            created_at:  record.created_at
          )
        end

        def map_to_persistence(order)
          {
            id:          order.id,
            customer_id: order.customer_id,
            store_id:    order.store_id,
            status:      order.status.value,
            total_cents: order.items.sum { |i| i.quantity * i.unit_price }
          }
        end

        def sync_items(order_record, items)
          order_record.order_item_records.destroy_all
          items.each do |item|
            order_record.order_item_records.create!(
              id:           item.id,
              product_id:   item.product_id,
              product_name: item.product_name,
              quantity:     item.quantity,
              unit_price:   item.unit_price
            )
          end
        end
      end
    end
  end
end