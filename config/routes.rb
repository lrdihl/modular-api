Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  if Rails.env.development?
    get '/api-docs', to: proc { |_env|
      [200, { 'Content-Type' => 'text/html' }, [<<~HTML
        <!DOCTYPE html>
        <html>
          <head>
            <title>Modular API - Docs</title>
            <link rel="stylesheet" href="https://unpkg.com/swagger-ui-dist/swagger-ui.css">
          </head>
          <body>
            <div id="swagger-ui"></div>
            <script src="https://unpkg.com/swagger-ui-dist/swagger-ui-bundle.js"></script>
            <script>
              SwaggerUIBundle({
                url: '/api-docs/openapi.yaml',
                dom_id: '#swagger-ui',
                presets: [SwaggerUIBundle.presets.apis, SwaggerUIBundle.SwaggerUIStandalonePreset],
                layout: 'BaseLayout'
              })
            </script>
          </body>
        </html>
      HTML
      ]]
    }

    get '/api-docs/openapi.yaml', to: proc { |_env|
      [200, { 'Content-Type' => 'text/yaml' }, [File.read(Rails.root.join('doc/openapi.yaml'))]]
    }
  end

  namespace :api do
    namespace :v1 do
      post "auth/login", to: "sessions#create"

      resources :orders, only: [:index, :show, :create] do
        member do
          patch :cancel
          get   :payment
        end
      end

      post "webhooks/payments/:id/simulate", to: "webhooks#payment"
    end
  end
  
end
