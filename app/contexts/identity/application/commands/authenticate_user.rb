module Identity::Application::Commands
  class AuthenticateUser
    include Dry::Monads[:result]
 
    def initialize(user_repository:, token_service:)
      @user_repository = user_repository
      @token_service = token_service
    end
 
    def call(email:, password:)
      user = @user_repository.find_by_email(email)
      return Failure(:invalid_credentials) unless user
      return Failure(:invalid_credentials) unless user.authenticate(password)
      return Failure(:account_inactive) unless user.active?
 
      token = @token_service.generate(user_id: user.id, role: user.role.value)
      Success({ token:, user: })
    end
  end
end
