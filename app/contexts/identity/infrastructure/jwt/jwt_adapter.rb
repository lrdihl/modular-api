module Identity::Infrastructure::Jwt
  class JwtAdapter
    ALGORITHM = "HS256".freeze
    EXPIRY = 24.hours
 
    def initialize(secret: Rails.application.credentials.jwt_secret || ENV.fetch("JWT_SECRET", "test_secret_key_for_development"))
        @secret = secret
    end
 
    def generate(payload)
      full_payload = payload.merge(exp: EXPIRY.from_now.to_i, iat: Time.current.to_i)
      JWT.encode(full_payload, @secret, ALGORITHM)
    end
 
    def decode(token)
      decoded = JWT.decode(token, @secret, true, { algorithm: ALGORITHM })
      decoded.first.symbolize_keys
    rescue JWT::ExpiredSignature
      raise Identity::Domain::Errors::TokenExpired
    rescue JWT::DecodeError
      raise Identity::Domain::Errors::TokenInvalid
    end
  end
end
