# module AuthHelpers
#   def identity_service
#     Identity::Application::IdentityService.new(
#       user_repository: Identity::Infrastructure::Repositories::UserRepository.new,
#       jwt_adapter:     Identity::Infrastructure::Jwt::JwtAdapter.new
#     )
#   end

#   def auth_headers_for(user)
#     result = identity_service.resolve_identity(
#       Identity::Infrastructure::Jwt::JwtAdapter.new.generate(
#         user_id: user.id, role: user.role
#       )
#     )
#     token = Identity::Infrastructure::Jwt::JwtAdapter.new.generate(
#       user_id: user.id, role: user.role
#     )
#     { "Authorization" => "Bearer #{token}" }
#   end
# end


module AuthHelpers
  def auth_headers_for(user)
    token = Identity::Infrastructure::Jwt::JwtAdapter.new.generate(
      user_id:  user.id,
      role:     user.role
    )
    { "Authorization" => "Bearer #{token}" }
  end
end