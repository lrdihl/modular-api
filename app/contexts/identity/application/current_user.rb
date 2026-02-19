module Identity
  module Application
    # Struct imutável que atravessa a fronteira entre contextos.
    # Orders recebe este objeto — nunca uma instância de Identity::Domain::User.
    # Mantido em Identity porque é Identity quem o produz e define seu contrato.
    CurrentUser = Data.define(:id, :role, :store_id) do
      def admin?    = role == "admin"
      def customer? = role == "customer"
      def seller?   = role == "seller"
    end
  end
end
