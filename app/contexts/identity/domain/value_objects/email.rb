module Identity::Domain::ValueObjects
  class Email
    REGEX = /\A[\w+\-.]+@[a-z\d\-.]+\.[a-z]+\z/i.freeze
 
    attr_reader :value
 
    def initialize(value)
      raise ArgumentError, "Invalid email: #{value}" unless value.match?(REGEX)
      @value = value.downcase.strip
      freeze
    end
 
    def ==(other) = other.is_a?(Email) && value == other.value
    def to_s = value
  end
end
