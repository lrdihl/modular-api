module Identity::Infrastructure::Repositories
  class UserRepository
    include Identity::Domain::Repositories::UserRepositoryInterface

    def find_by_id(id)
      record = Identity::Infrastructure::Persistence::UserRecord.find_by(id: id)
      return nil unless record
      map_to_domain(record)
    end

    def find_by_email(email)
      record = Identity::Infrastructure::Persistence::UserRecord.find_by(email: email.to_s.downcase.strip)
      return nil unless record
      map_to_domain(record)
    end

    def exists_by_email?(email)
      Identity::Infrastructure::Persistence::UserRecord.exists?(email: email.to_s.downcase.strip)
    end

    def save(user)
      record = Identity::Infrastructure::Persistence::UserRecord.find_or_initialize_by(id: user.id)
      record.assign_attributes(map_to_persistence(user))
      record.save!
      user
    end

    private

    def map_to_domain(record)
      store_id = record.store&.id

      Identity::Domain::Entities::User.new(
        id:              record.id,
        email:           record.email,
        hashed_password: record.hashed_password,
        role:            record.role,
        active:          record.active,
        store_id:        store_id,
        created_at:      record.created_at
      )
    end

    def map_to_persistence(user)
      { email: user.email.to_s, hashed_password: user.hashed_password, role: user.role.value }
    end
  end
end