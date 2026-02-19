module Identity::Domain::ValueObjects
  class Role
    VALID_ROLES = %w[admin customer seller].freeze
 
    attr_reader :value
 
    def initialize(value)
      raise ArgumentError, "Invalid role: #{value}" unless VALID_ROLES.include?(value.to_s)
      @value = value.to_s
      freeze
    end
 
    def admin?    = value == "admin"
    def customer? = value == "customer"
    def seller?   = value == "seller"
  end
end

