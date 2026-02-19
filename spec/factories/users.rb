FactoryBot.define do
  factory :user, class: "Identity::Infrastructure::Persistence::UserRecord" do
    id            { SecureRandom.uuid }
    email         { Faker::Internet.unique.email }
    hashed_password { BCrypt::Password.create("password123") }
    role          { "customer" }
    active        { true }
  end
end