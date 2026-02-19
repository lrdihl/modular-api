module OrderHelpers
  def build_pending_order(customer_id:, store_id: SecureRandom.uuid, items: [])
    Orders::Domain::Entities::Order.new(
      id:          SecureRandom.uuid,
      customer_id: customer_id,
      store_id:    store_id,
      status:      "pending",
      items:       items
    )
  end

  def build_domain_order(customer_id: SecureRandom.uuid, store_id: SecureRandom.uuid, status: "pending")
    Orders::Domain::Entities::Order.new(
      id:          SecureRandom.uuid,
      customer_id: customer_id,
      store_id:    store_id,
      status:      status,
      items:       []
    )
  end

  def valid_order_params
    {
      store_id: SecureRandom.uuid,
      items: [{
        product_id:   SecureRandom.uuid,
        product_name: "Produto Teste",
        quantity:     2,
        unit_price:   "19.90"
      }]
    }
  end

  # Cria um pedido real no banco para specs de request
  def create_order_for(user)
    repo = Orders::Infrastructure::Repositories::OrderRepository.new
    order = Orders::Domain::Entities::Order.new(
      id:          SecureRandom.uuid,
      customer_id: user.id,
      store_id:    SecureRandom.uuid,
      status:      "pending",
      items:       [
        Orders::Domain::Entities::OrderItem.new(
          id:           SecureRandom.uuid,
          product_id:   SecureRandom.uuid,
          product_name: "Produto",
          quantity:     1,
          unit_price:   "10.00"
        )
      ]
    )
    repo.save(order)
    order
  end

  def json_body
    JSON.parse(response.body)
  end
end