require 'rails_helper'

RSpec.describe Identity::Application::Commands::AuthenticateUser do
  let(:user_repository) { instance_double(Identity::Infrastructure::Repositories::UserRepository) }
  let(:token_service)   { instance_double(Identity::Infrastructure::Jwt::JwtAdapter) }
  let(:command)         { described_class.new(user_repository:, token_service:) }

  let(:hashed_password) { BCrypt::Password.create("correct_password") }
  let(:user) do
    Identity::Domain::Entities::User.new(
      id:              SecureRandom.uuid,
      email:           "john@example.com",
      hashed_password: hashed_password,
      role:            "customer",
      active:          true
    )
  end

  describe "#call" do
    context "com credenciais válidas" do
      before do
        allow(user_repository).to receive(:find_by_email).with("john@example.com").and_return(user)
        allow(token_service).to receive(:generate).and_return("jwt.token.here")
      end

      it "retorna Success com token e user" do
        result = command.call(email: "john@example.com", password: "correct_password")
        expect(result).to be_success
        expect(result.value![:token]).to eq("jwt.token.here")
        expect(result.value![:user]).to eq(user)
      end

      it "gera token com user_id e role" do
        expect(token_service).to receive(:generate).with(
          user_id: user.id,
          role:    "customer"
        )
        command.call(email: "john@example.com", password: "correct_password")
      end
    end

    context "quando user não existe" do
      before do
        allow(user_repository).to receive(:find_by_email).and_return(nil)
      end

      it "retorna Failure(:invalid_credentials)" do
        result = command.call(email: "ghost@example.com", password: "any")
        expect(result).to be_failure
        expect(result.failure).to eq(:invalid_credentials)
      end

      it "não gera token" do
        expect(token_service).not_to receive(:generate)
        command.call(email: "ghost@example.com", password: "any")
      end
    end

    context "quando senha está errada" do
      before do
        allow(user_repository).to receive(:find_by_email).and_return(user)
      end

      it "retorna Failure(:invalid_credentials)" do
        result = command.call(email: "john@example.com", password: "wrong_password")
        expect(result).to be_failure
        expect(result.failure).to eq(:invalid_credentials)
      end
    end

    context "quando conta está inativa" do
      let(:inactive_user) do
        Identity::Domain::Entities::User.new(
          id:              SecureRandom.uuid,
          email:           "john@example.com",
          hashed_password: hashed_password,
          role:            "customer",
          active:          false
        )
      end

      before do
        allow(user_repository).to receive(:find_by_email).and_return(inactive_user)
      end

      it "retorna Failure(:account_inactive)" do
        result = command.call(email: "john@example.com", password: "correct_password")
        expect(result).to be_failure
        expect(result.failure).to eq(:account_inactive)
      end

      it "não gera token" do
        expect(token_service).not_to receive(:generate)
        command.call(email: "john@example.com", password: "correct_password")
      end
    end
  end
end