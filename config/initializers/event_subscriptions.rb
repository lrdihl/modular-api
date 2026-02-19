Rails.application.config.after_initialize do
  EventBus.subscribe(
    Orders::Domain::Events::OrderCreated,
    ->(event) {
      Orders::Application::Handlers::OrderCreatedHandler.perform_later(
        order_id: event.order_id,
        amount:   event.amount
      )
    }
  )

  EventBus.subscribe(
    Payments::Domain::Events::PaymentProcessed,
    ->(event) {
      Payments::Application::Handlers::PaymentProcessedHandler.perform_later(
        order_id: event.order_id
      )
    }
  )
end