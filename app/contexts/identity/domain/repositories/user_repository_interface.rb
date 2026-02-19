module Identity::Domain::Repositories
  module UserRepositoryInterface
    def find_by_id(id)          = raise NotImplementedError
    def find_by_email(email)    = raise NotImplementedError
    def save(user)              = raise NotImplementedError
    def exists_by_email?(email) = raise NotImplementedError
  end
end
