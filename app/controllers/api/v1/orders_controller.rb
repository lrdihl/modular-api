module Api::V1
  class OrdersController < BaseController
    def index
      result = list_orders.call(current_user:)
      handle_result(result.fmap { |orders| V1::Serializers::OrderSerializer.many(orders) })
    end

    def show
      result = find_order.call(order_id: params[:id], current_user:)
      handle_result(result.fmap { |order| V1::Serializers::OrderSerializer.one(order) })
    end

    def create
      result = create_order.call(
        current_user: current_user,
        store_id:     params[:store_id],
        items:        order_params[:items] || []
      )
      handle_result(result.fmap { |order| V1::Serializers::OrderSerializer.one(order) }, status: :created)
    end

    def cancel
      result = cancel_order.call(order_id: params[:id], current_user:)
      handle_result(result.fmap { |order| V1::Serializers::OrderSerializer.one(order) })
    end

    def payment
      result = find_order.call(order_id: params[:id], current_user:)

      return handle_result(result) if result.failure?

      order   = result.value!
      payment = Payments::Infrastructure::Repositories::PaymentRepository.new
                  .find_by_order_id(order.id)

      if payment
        render json: {
          data: {
            id:         payment.id,
            order_id:   payment.order_id,
            status:     payment.status.value,
            amount:     payment.amount.to_s,
            gateway_id: payment.gateway_id,
            created_at: payment.created_at
          }
        }, status: :ok
      else
        render json: { error: "Payment not found" }, status: :not_found
      end
    end

    private

    def order_params
      params.permit(:store_id, items: [:product_id, :product_name, :quantity, :unit_price])
    end

    def create_order     = Orders::Application::Commands::CreateOrder.new(order_repository:, access_policy:)
    def cancel_order     = Orders::Application::Commands::CancelOrder.new(order_repository:, access_policy:)
    def list_orders      = Orders::Application::Queries::ListOrders.new(order_repository:, access_policy:)
    def find_order       = Orders::Application::Queries::FindOrder.new(order_repository:, access_policy:)
    def order_repository = Orders::Infrastructure::Repositories::OrderRepository.new
    def access_policy    = Orders::Application::Policies::OrderAccessPolicy.new
  end
end