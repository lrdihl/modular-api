module Api
  module V1
    class WebhooksController < ActionController::API
      include Dry::Monads[:result]

      def payment
        result = simulate_webhook.call(
          payment_id: params[:id],
          status:     params[:status]
        )

        case result
        in Success(payment)
          render json: {
            data: {
              payment_id: payment.id,
              order_id:   payment.order_id,
              status:     payment.status.value,
              amount:     payment.amount.to_s
            }
          }, status: :ok
        in Failure(:payment_not_found)
          render json: { error: "Payment not found" }, status: :not_found
        in Failure(:invalid_status)
          render json: { error: "Status must be 'paid' or 'failed'" }, status: :unprocessable_content
        in Failure(:invalid_transition)
          render json: { error: "Payment already processed" }, status: :unprocessable_content
        end
      end

      private

      def simulate_webhook
        Payments::Application::Commands::SimulateWebhook.new(
          payment_repository: Payments::Infrastructure::Repositories::PaymentRepository.new
        )
      end
    end
  end
end