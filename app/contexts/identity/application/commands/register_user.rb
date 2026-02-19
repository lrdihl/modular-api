module Identity
  module Application
    module Commands
      class RegisterUser
        include Dry::Monads[:result]

        def initialize(user_repository:)
          @user_repository = user_repository
        end

        def call(email:, password:, role: "customer")
          return Failure(:email_taken) if @user_repository.exists_by_email?(email)

          hashed_password = BCrypt::Password.create(password)

          user = Identity::Domain::Entities::User.new(
            id:              SecureRandom.uuid,
            email:           email,
            hashed_password: hashed_password,
            role:            role,
            active:          true
          )

          @user_repository.save(user)
          Success(user)
        rescue ArgumentError => e
          Failure(:invalid_data)
        end
      end
    end
  end
end