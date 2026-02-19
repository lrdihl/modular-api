module Api::V1
  class BaseController < ActionController::API
    include Dry::Monads[:result]

    before_action :authenticate_request!

    rescue_from Api::Errors::Unauthorized, with: :render_unauthorized
    rescue_from Identity::Domain::Errors::TokenExpired, with: :render_unauthorized
    rescue_from Identity::Domain::Errors::TokenInvalid, with: :render_unauthorized

    private

    attr_reader :current_user

    def authenticate_request!
      token = extract_token
      raise Api::Errors::Unauthorized, "Token ausente" unless token

      result = identity_service.resolve_identity(token)
      result.either(
        ->(user)  { @current_user = user },
        ->(_)     { raise Api::Errors::Unauthorized, "Token inválido" }
      )
    end

    def extract_token
      header = request.headers["Authorization"]
      header&.match(/\ABearer (.+)\z/)&.captures&.first
    end

    def identity_service
      @identity_service ||= Identity::Application::IdentityService.new(
        user_repository: Identity::Infrastructure::Repositories::UserRepository.new,
        jwt_adapter:     Identity::Infrastructure::Jwt::JwtAdapter.new
      )
    end

    def render_success(data, status: :ok)
      render json: { data: }, status:
    end

    def render_failure(errors, status: :unprocessable_entity)
      render json: { errors: }, status:
    end

    def render_unauthorized(exception)
      render json: { error: exception.message }, status: :unauthorized
    end

    def handle_result(result, status: :ok)
      if result.success?
        render_success(result.value!, status:)
      elsif result.failure?
        case result.failure
        when :forbidden       then render json: { error: "Forbidden" }, status: :forbidden
        when :order_not_found then render json: { error: "Not found" }, status: :not_found
        when :invalid_transition then render json: { errors: ["invalid_transition"] }, status: :unprocessable_entity
        else render_failure([result.failure])
        end
      end
    end
  end
end