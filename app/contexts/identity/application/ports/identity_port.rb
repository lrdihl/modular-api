module Identity
  module Application
    module Ports
      module IdentityPort
        # Contrato que qualquer implementador deve cumprir.
        # Retorna Dry::Monads::Result com CurrentUser ou Failure.
        # Orders depende APENAS deste módulo — nunca de IdentityService diretamente.
        def resolve_identity(token)
          raise NotImplementedError, "#{self.class}#resolve_identity não implementado"
        end
      end
    end
  end
end
