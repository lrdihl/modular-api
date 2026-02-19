module V1::Serializers
  class OrderSerializer
    def self.one(order)
      {
        id:          order.id,
        customer_id: order.customer_id,
        store_id:    order.store_id,
        status:      order.status.value,
        total:       order.total.amount.to_s,
        items:       order.items.map { |item| serialize_item(item) },
        created_at:  order.created_at
      }
    end

    def self.many(orders)
      orders.map { |order| one(order) }
    end

    def self.serialize_item(item)
      {
        id:           item.id,
        product_id:   item.product_id,
        product_name: item.product_name,
        quantity:     item.quantity,
        unit_price:   item.unit_price.to_s,
        subtotal:     item.subtotal.amount.to_s,
      }
    end
    private_class_method :serialize_item
  end
end