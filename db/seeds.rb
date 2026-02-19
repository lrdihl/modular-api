# db/seeds.rb
puts "Limpando dados anteriores..."
Identity::Infrastructure::Persistence::StoreRecord.destroy_all
Payments::Infrastructure::Persistence::PaymentRecord.destroy_all
Orders::Infrastructure::Persistence::OrderItemRecord.destroy_all
Orders::Infrastructure::Persistence::OrderRecord.destroy_all
Identity::Infrastructure::Persistence::UserRecord.destroy_all

puts "\nCriando usuários..."

# Admin
admin_record = Identity::Infrastructure::Persistence::UserRecord.create!(
  id:              SecureRandom.uuid,
  email:           "admin@example.com",
  hashed_password: BCrypt::Password.create("password123"),
  role:            "admin",
  active:          true
)
puts "  Admin: #{admin_record.email}"

# Seller 1 + Loja 1
seller1_record = Identity::Infrastructure::Persistence::UserRecord.create!(
  id:              SecureRandom.uuid,
  email:           "seller1@example.com",
  hashed_password: BCrypt::Password.create("password123"),
  role:            "seller",
  active:          true
)
store1_record = Identity::Infrastructure::Persistence::StoreRecord.create!(
  id:      SecureRandom.uuid,
  user_id: seller1_record.id,
  name:    "Loja Alpha"
)
puts "  Seller 1: #{seller1_record.email}"
puts "  Loja 1:   #{store1_record.name} (id: #{store1_record.id})"

# Seller 2 + Loja 2
seller2_record = Identity::Infrastructure::Persistence::UserRecord.create!(
  id:              SecureRandom.uuid,
  email:           "seller2@example.com",
  hashed_password: BCrypt::Password.create("password123"),
  role:            "seller",
  active:          true
)
store2_record = Identity::Infrastructure::Persistence::StoreRecord.create!(
  id:      SecureRandom.uuid,
  user_id: seller2_record.id,
  name:    "Loja Beta"
)
puts "  Seller 2: #{seller2_record.email}"
puts "  Loja 2:   #{store2_record.name} (id: #{store2_record.id})"

# Customer 1
customer1_record = Identity::Infrastructure::Persistence::UserRecord.create!(
  id:              SecureRandom.uuid,
  email:           "customer1@example.com",
  hashed_password: BCrypt::Password.create("password123"),
  role:            "customer",
  active:          true
)
puts "  Customer 1: #{customer1_record.email}"

# Customer 2
customer2_record = Identity::Infrastructure::Persistence::UserRecord.create!(
  id:              SecureRandom.uuid,
  email:           "customer2@example.com",
  hashed_password: BCrypt::Password.create("password123"),
  role:            "customer",
  active:          true
)
puts "  Customer 2: #{customer2_record.email}"

# Orders
puts "\nCriando orders..."
repo = Orders::Infrastructure::Repositories::OrderRepository.new

# Customer 1 → Loja 1
order_c1_s1 = repo.save(Orders::Domain::Entities::Order.new(
  id:          SecureRandom.uuid,
  customer_id: customer1_record.id,
  store_id:    store1_record.id,
  status:      "pending",
  items:       [
    Orders::Domain::Entities::OrderItem.new(
      id: SecureRandom.uuid, product_id: SecureRandom.uuid,
      product_name: "Tênis Nike", quantity: 1, unit_price: "399.90"
    )
  ]
))
puts "  Order C1→S1: #{order_c1_s1.id} (pending)"

# Customer 1 → Loja 2
order_c1_s2 = repo.save(Orders::Domain::Entities::Order.new(
  id:          SecureRandom.uuid,
  customer_id: customer1_record.id,
  store_id:    store2_record.id,
  status:      "confirmed",
  items:       [
    Orders::Domain::Entities::OrderItem.new(
      id: SecureRandom.uuid, product_id: SecureRandom.uuid,
      product_name: "Camiseta", quantity: 2, unit_price: "59.90"
    )
  ]
))
puts "  Order C1→S2: #{order_c1_s2.id} (confirmed)"

# Customer 2 → Loja 1
order_c2_s1 = repo.save(Orders::Domain::Entities::Order.new(
  id:          SecureRandom.uuid,
  customer_id: customer2_record.id,
  store_id:    store1_record.id,
  status:      "pending",
  items:       [
    Orders::Domain::Entities::OrderItem.new(
      id: SecureRandom.uuid, product_id: SecureRandom.uuid,
      product_name: "Calça Jeans", quantity: 1, unit_price: "199.90"
    )
  ]
))
puts "  Order C2→S1: #{order_c2_s1.id} (pending)"

# Customer 2 → Loja 2
order_c2_s2 = repo.save(Orders::Domain::Entities::Order.new(
  id:          SecureRandom.uuid,
  customer_id: customer2_record.id,
  store_id:    store2_record.id,
  status:      "confirmed",
  items:       [
    Orders::Domain::Entities::OrderItem.new(
      id: SecureRandom.uuid, product_id: SecureRandom.uuid,
      product_name: "Boné", quantity: 3, unit_price: "49.90"
    )
  ]
))
puts "  Order C2→S2: #{order_c2_s2.id} (confirmed)"

# após criar as orders, adiciona antes do puts final:

puts "\nCriando payments..."
payment_repo = Payments::Infrastructure::Repositories::PaymentRepository.new

# Payment para order C1→S1 (pending — aguardando pagamento)
payment1 = payment_repo.save(Payments::Domain::Entities::Payment.new(
  id:       SecureRandom.uuid,
  order_id: order_c1_s1.id,
  amount:   399.90,
  status:   "pending"
))
puts "  Payment order C1→S1: #{payment1.id} (pending)"

# Payment para order C1→S2 (paid — order confirmada)
payment2 = payment_repo.save(Payments::Domain::Entities::Payment.new(
  id:         SecureRandom.uuid,
  order_id:   order_c1_s2.id,
  amount:     119.80,
  status:     "paid",
  gateway_id: "simulated_seed_001"
))
puts "  Payment order C1→S2: #{payment2.id} (paid)"

# Payment para order C2→S1 (pending — aguardando pagamento)
payment3 = payment_repo.save(Payments::Domain::Entities::Payment.new(
  id:       SecureRandom.uuid,
  order_id: order_c2_s1.id,
  amount:   199.90,
  status:   "pending"
))
puts "  Payment order C2→S1: #{payment3.id} (pending)"

# Payment para order C2→S2 (paid — order confirmada)
payment4 = payment_repo.save(Payments::Domain::Entities::Payment.new(
  id:         SecureRandom.uuid,
  order_id:   order_c2_s2.id,
  amount:     149.70,
  status:     "paid",
  gateway_id: "simulated_seed_002"
))
puts "  Payment order C2→S2: #{payment4.id} (paid)"

puts "\n#{"=" * 60}"
puts "SEED CONCLUÍDO"
puts "=" * 60

puts "Credenciais:"
puts "\n  Admin:"
puts "    email:    admin@example.com"
puts "    password: password123"

puts "\n  Seller 1 (Loja Alpha):"
puts "    email:    seller1@example.com"
puts "    password: password123"
puts "    store_id: #{store1_record.id}"

puts "\n  Seller 2 (Loja Beta):"
puts "    email:    seller2@example.com"
puts "    password: password123"
puts "    store_id: #{store2_record.id}"

puts "\n  Customer 1:"
puts "    email:    customer1@example.com"
puts "    password: password123"

puts "\n  Customer 2:"
puts "    email:    customer2@example.com"
puts "    password: password123"

puts "\nOrders:"
puts "\n  #{order_c1_s1.id} → Customer1 na Loja Alpha (pending)"
puts "  #{order_c1_s2.id} → Customer1 na Loja Beta  (confirmed)"
puts "  #{order_c2_s1.id} → Customer2 na Loja Alpha (pending)"
puts "  #{order_c2_s2.id} → Customer2 na Loja Beta  (confirmed)"

puts "\nPayments:"
puts "\n  #{payment1.id} → Order C1→S1 (pending)"
puts "  #{payment2.id} → Order C1→S2 (paid)"
puts "  #{payment3.id} → Order C2→S1 (pending)"
puts "  #{payment4.id} → Order C2→S2 (paid)"
puts "=" * 60