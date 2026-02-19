# spec/contexts/identity/infrastructure/repositories/user_repository_spec.rb
require 'rails_helper'

RSpec.describe Identity::Infrastructure::Repositories::UserRepository do
  let(:repo) { described_class.new }

  describe "#save + #find_by_id" do
    it "persiste e recupera um user por id" do
      user = build_domain_user
      repo.save(user)

      found = repo.find_by_id(user.id)
      expect(found.id).to eq(user.id)
      expect(found.email.to_s).to eq(user.email.to_s)
      expect(found.role.value).to eq(user.role.value)
    end

    it "retorna nil para id inexistente" do
      expect(repo.find_by_id(SecureRandom.uuid)).to be_nil
    end
  end

  describe "#find_by_email" do
    it "retorna user pelo email" do
      user = build_domain_user(email: "find@example.com")
      repo.save(user)

      found = repo.find_by_email("find@example.com")
      expect(found.id).to eq(user.id)
    end

    it "retorna nil para email inexistente" do
      expect(repo.find_by_email("ghost@example.com")).to be_nil
    end

    it "é case-insensitive" do
      user = build_domain_user(email: "upper@example.com")
      repo.save(user)

      found = repo.find_by_email("UPPER@EXAMPLE.COM")
      expect(found).not_to be_nil
    end
  end

  describe "#exists_by_email?" do
    it "retorna true se email existe" do
      user = build_domain_user(email: "exists@example.com")
      repo.save(user)

      expect(repo.exists_by_email?("exists@example.com")).to be true
    end

    it "retorna false se email não existe" do
      expect(repo.exists_by_email?("ghost@example.com")).to be false
    end
  end

  describe "#save (update)" do
    it "atualiza user existente sem duplicar" do
      user = build_domain_user
      repo.save(user)
      repo.save(user)

      count = Identity::Infrastructure::Persistence::UserRecord.where(id: user.id).count
      expect(count).to eq(1)
    end
  end

  def build_domain_user(email: "user_#{SecureRandom.hex(4)}@example.com", role: "customer")
    Identity::Domain::Entities::User.new(
      id:              SecureRandom.uuid,
      email:           email,
      hashed_password: BCrypt::Password.create("password123"),
      role:            role,
      active:          true
    )
  end
end