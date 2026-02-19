module Identity::Infrastructure::Persistence
  class StoreRecord < ApplicationRecord
    self.table_name = "stores"

    belongs_to :user, class_name: "Identity::Infrastructure::Persistence::UserRecord",
                      foreign_key: :user_id
  end
end