require 'rails_helper'

RSpec.describe Identity::Infrastructure::Jwt::JwtAdapter do
  let(:adapter) { described_class.new }

  describe "#generate + #decode" do
    it "gera e decodifica um token válido" do
      payload = { user_id: SecureRandom.uuid, role: "customer" }
      token   = adapter.generate(payload)
      decoded = adapter.decode(token)

      expect(decoded[:user_id]).to eq(payload[:user_id])
      expect(decoded[:role]).to eq(payload[:role])
    end
  end

  describe "#decode" do
    it "levanta TokenExpired para token expirado" do
      expired_token = JWT.encode(
        { user_id: "123", exp: 1.hour.ago.to_i },
        Rails.application.credentials.jwt_secret || ENV.fetch("JWT_SECRET", "test_secret_key_for_development"),
        "HS256"
      )
      expect { adapter.decode(expired_token) }.to raise_error(Identity::Domain::Errors::TokenExpired)
    end

    it "levanta TokenInvalid para token malformado" do
      expect { adapter.decode("token.invalido.aqui") }.to raise_error(Identity::Domain::Errors::TokenInvalid)
    end
  end
end