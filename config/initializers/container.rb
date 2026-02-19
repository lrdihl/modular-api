class ApplicationContainer
  class << self
    def jwt_adapter
      @jwt_adapter ||= Identity::Infrastructure::Jwt::JwtAdapter.new
    end
 
    def user_repository
      Identity::Infrastructure::Repositories::UserRepository.new
    end
 
    def identity_service
      @identity_service ||= Identity::Application::IdentityService.new(
        user_repository: user_repository,
        jwt_adapter: jwt_adapter
      )
    end
 
    def order_repository
      Orders::Infrastructure::Repositories::OrderRepository.new
    end
  end
end
