module Identity::Infrastructure::Persistence
  class UserRecord < ApplicationRecord
    self.table_name = "users"

    has_one :store, class_name: "Identity::Infrastructure::Persistence::StoreRecord", foreign_key: :user_id

    validates :email, presence: true, uniqueness: true
    validates :role, inclusion: { in: %w[admin customer seller] }
  end
end
