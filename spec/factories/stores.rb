FactoryBot.define do
  factory :store, class: "Identity::Infrastructure::Persistence::StoreRecord" do
    id   { SecureRandom.uuid }
    name { Faker::Company.name }
    association :user, factory: :user, role: "seller"
  end
end