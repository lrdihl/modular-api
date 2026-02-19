module Identity
  module Domain
    module Entities
      class User
        attr_reader :id, :email, :hashed_password, :role, :active, :store_id, :created_at
  
        def initialize(id:, email:, hashed_password:, role:, active: true, store_id: nil, created_at: Time.current)
          @id = id
          @email = Identity::Domain::ValueObjects::Email.new(email)
          @hashed_password = hashed_password
          @role = Identity::Domain::ValueObjects::Role.new(role)
          @active = active
          @store_id = store_id
          @created_at = created_at
          freeze
        end
  
        def active?   = active == true
        def admin?    = role.admin?
        def customer? = role.customer?
        def seller?   = role.seller?
  
        def authenticate(plain_password)
          BCrypt::Password.new(hashed_password) == plain_password
        end
  
        def can_access_order?(order)
          admin? || (customer? && order.customer_id == id) ||
            (seller? && order.store_id == store_id)
        end
      end
    end
  end
end
