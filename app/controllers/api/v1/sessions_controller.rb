module Api
  module V1
    class SessionsController < ActionController::API
      include Dry::Monads[:result]

      def create
        result = authenticate_user.call(
          email:    params[:email],
          password: params[:password]
        )

        case result
        in Success({ token:, user: })
          render json: {
            data: {
              token: token,
              user: {
                id:    user.id,
                email: user.email.to_s,
                role:  user.role.value
              }
            }
          }, status: :ok
        in Failure(:invalid_credentials)
          render json: { error: "Email ou senha inválidos" }, status: :unauthorized
        in Failure(:account_inactive)
          render json: { error: "Conta inativa" }, status: :unauthorized
        end
      end

      private

      def authenticate_user
        Identity::Application::Commands::AuthenticateUser.new(
          user_repository: Identity::Infrastructure::Repositories::UserRepository.new,
          token_service:   Identity::Infrastructure::Jwt::JwtAdapter.new
        )
      end
    end
  end
end