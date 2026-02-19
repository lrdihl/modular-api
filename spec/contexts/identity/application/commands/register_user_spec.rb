require 'rails_helper'

RSpec.describe Identity::Application::Commands::RegisterUser do
  let(:user_repository) { instance_double(Identity::Infrastructure::Repositories::UserRepository) }
  let(:command)         { described_class.new(user_repository:) }

  describe "#call" do
    context "quando email ainda não existe" do
      before do
        allow(user_repository).to receive(:exists_by_email?).and_return(false)
        allow(user_repository).to receive(:save) { |user| user }
      end

      it "retorna Success com o user criado" do
        result = command.call(email: "john@example.com", password: "secret123")
        expect(result).to be_success
      end

      it "cria user com role customer por padrão" do
        result = command.call(email: "john@example.com", password: "secret123")
        expect(result.value!.role.value).to eq("customer")
      end

      it "cria user com role customizado" do
        result = command.call(email: "admin@example.com", password: "secret123", role: "admin")
        expect(result.value!.role.value).to eq("admin")
      end

      it "faz hash da senha — não armazena em plain text" do
        result = command.call(email: "john@example.com", password: "secret123")
        hashed = result.value!.hashed_password
        expect(hashed).to start_with("$2a$")
        expect(BCrypt::Password.new(hashed)).to eq("secret123")
      end

      it "persiste o user no repositório" do
        expect(user_repository).to receive(:save)
        command.call(email: "john@example.com", password: "secret123")
      end
    end

    context "quando email já existe" do
      before do
        allow(user_repository).to receive(:exists_by_email?).and_return(true)
      end

      it "retorna Failure(:email_taken)" do
        result = command.call(email: "john@example.com", password: "secret123")
        expect(result).to be_failure
        expect(result.failure).to eq(:email_taken)
      end

      it "não tenta persistir o user" do
        expect(user_repository).not_to receive(:save)
        command.call(email: "john@example.com", password: "secret123")
      end
    end

    context "quando email é inválido" do
      before do
        allow(user_repository).to receive(:exists_by_email?).and_return(false)
      end

      it "retorna Failure(:invalid_data)" do
        result = command.call(email: "email_invalido", password: "secret123")
        expect(result).to be_failure
        expect(result.failure).to eq(:invalid_data)
      end
    end

    context "quando role é inválida" do
      before do
        allow(user_repository).to receive(:exists_by_email?).and_return(false)
      end

      it "retorna Failure(:invalid_data)" do
        result = command.call(email: "john@example.com", password: "secret123", role: "superuser")
        expect(result).to be_failure
        expect(result.failure).to eq(:invalid_data)
      end
    end
  end
end