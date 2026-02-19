module Identity
  module Application
    class IdentityService
      include Ports::IdentityPort       # declara que cumpre o contrato
      include Dry::Monads[:result]
 
      def initialize(user_repository:, jwt_adapter:)
        @user_repository = user_repository  # Identity::Domain::Repositories::UserRepositoryInterface
        @jwt_adapter = jwt_adapter           # Identity::Infrastructure::Jwt::JwtAdapter
      end
 
      def resolve_identity(token)
        payload = @jwt_adapter.decode(token)
        user    = @user_repository.find_by_id(payload[:user_id])
        return Failure(:user_not_found) unless user
        return Failure(:account_inactive) unless user.active?
 
        Success(CurrentUser.new(
          id:       user.id,
          role:     user.role.value,
          store_id: user.store_id
        ))
      end
    end
  end
end
