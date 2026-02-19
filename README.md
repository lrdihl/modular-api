# Modular API

API REST construída com **Ruby on Rails 8** seguindo os princípios de **Modular Monolith** e **Domain-Driven Design (DDD)**. O projeto serve como referência arquitetural para aplicações Rails que precisam de separação clara de responsabilidades, testabilidade e escalabilidade.

---

## Sumário

- [Arquitetura](#arquitetura)
- [Tecnologias](#tecnologias)
- [Estrutura de Pastas](#estrutura-de-pastas)
- [Domínios](#domínios)
- [Fluxo de Eventos](#fluxo-de-eventos)
- [Instalação e Configuração](#instalação-e-configuração)
- [Variáveis de Ambiente](#variáveis-de-ambiente)
- [Comandos](#comandos)
- [API Reference](#api-reference)
- [Autenticação](#autenticação)
- [Testes](#testes)
- [Cobertura de Código](#cobertura-de-código)
- [Documentação Interativa](#documentação-interativa)
- [Decisões Arquiteturais](#decisões-arquiteturais)

---

## Arquitetura

O projeto segue a estrutura de **Modular Monolith com DDD**, onde cada contexto de negócio é isolado em sua própria pasta dentro de `app/contexts/`. A comunicação entre contextos é feita exclusivamente via **ports e interfaces**, nunca por referência direta entre implementações.

```
┌─────────────────────────────────────────────────────┐
│                    API Layer                        │
│           Controllers + Serializers                 │
└──────────────────────┬──────────────────────────────┘
                       │
        ┌──────────────┼──────────────┐
        ▼              ▼              ▼
┌──────────────┐ ┌──────────────┐ ┌──────────────┐
│   Identity   │ │    Orders    │ │   Payments   │
│   Context    │ │   Context    │ │   Context    │
│              │ │              │ │              │
│  Domain      │ │  Domain      │ │  Domain      │
│  Application │ │  Application │ │  Application │
│  Infrastr.   │ │  Infrastr.   │ │  Infrastr.   │
└──────────────┘ └──────────────┘ └──────────────┘
        │              │              │
        └──────────────┼──────────────┘
                       │
              ┌────────▼────────┐
              │   Event Bus     │
              │  (Assíncrono)   │
              │    Sidekiq      │
              └─────────────────┘
```

### Princípios aplicados

- **Domain** nunca conhece Rails, ActiveRecord ou qualquer framework
- **Application** orquestra use cases usando domain objects
- **Infrastructure** é o único lugar com ActiveRecord e dependências externas
- Comunicação entre contextos via **ports/interfaces** e **domain events**
- **Use cases** retornam `Dry::Monads::Result` — sem exceções para controle de fluxo

---

## Tecnologias

| Tecnologia | Versão | Uso |
|---|---|---|
| Ruby | 4.0.1 | Linguagem |
| Rails | 8.0.4 | Framework |
| PostgreSQL | 18 | Banco de dados |
| Redis | 7 | Fila de jobs |
| Sidekiq | 8.1 | Background jobs |
| dry-monads | 1.9 | Result monad |
| bcrypt | - | Hash de senhas |
| jwt | - | Autenticação |
| RSpec | 3.13 | Testes |
| SimpleCov | - | Cobertura de código |
| rspec-openapi | - | Geração de docs OpenAPI |

---

## Estrutura de Pastas

```
app/
├── api/
│   └── v1/
│       └── serializers/
│           └── order_serializer.rb
├── contexts/
│   ├── identity/
│   │   ├── domain/
│   │   │   ├── entities/user.rb
│   │   │   ├── value_objects/email.rb
│   │   │   ├── value_objects/role.rb
│   │   │   ├── repositories/user_repository_interface.rb
│   │   │   └── errors.rb
│   │   ├── application/
│   │   │   ├── commands/authenticate_user.rb
│   │   │   ├── commands/register_user.rb
│   │   │   ├── ports/identity_port.rb
│   │   │   ├── current_user.rb
│   │   │   └── identity_service.rb
│   │   └── infrastructure/
│   │       ├── persistence/user_record.rb
│   │       ├── persistence/store_record.rb
│   │       ├── repositories/user_repository.rb
│   │       └── jwt/jwt_adapter.rb
│   ├── orders/
│   │   ├── domain/
│   │   │   ├── entities/order.rb
│   │   │   ├── entities/order_item.rb
│   │   │   ├── value_objects/order_status.rb
│   │   │   ├── value_objects/money.rb
│   │   │   ├── repositories/order_repository_interface.rb
│   │   │   ├── events/order_created.rb
│   │   │   └── errors.rb
│   │   ├── application/
│   │   │   ├── commands/create_order.rb
│   │   │   ├── commands/cancel_order.rb
│   │   │   ├── queries/list_orders.rb
│   │   │   ├── queries/find_order.rb
│   │   │   ├── policies/order_access_policy.rb
│   │   │   └── handlers/order_created_handler.rb
│   │   └── infrastructure/
│   │       ├── persistence/order_record.rb
│   │       ├── persistence/order_item_record.rb
│   │       └── repositories/order_repository.rb
│   └── payments/
│       ├── domain/
│       │   ├── entities/payment.rb
│       │   ├── value_objects/payment_status.rb
│       │   ├── repositories/payment_repository_interface.rb
│       │   ├── events/payment_processed.rb
│       │   ├── events/payment_failed.rb
│       │   └── errors.rb
│       ├── application/
│       │   ├── commands/create_payment.rb
│       │   ├── commands/simulate_webhook.rb
│       │   └── handlers/payment_processed_handler.rb
│       └── infrastructure/
│           ├── persistence/payment_record.rb
│           └── repositories/payment_repository.rb
├── controllers/
│   └── api/v1/
│       ├── base_controller.rb
│       ├── sessions_controller.rb
│       ├── orders_controller.rb
│       └── webhooks_controller.rb
└── events/
    ├── base_event.rb
    └── event_bus.rb
```

---

## Domínios

### Identity

Responsável por autenticação e gerenciamento de usuários.

**Roles disponíveis:** `admin`, `customer`, `seller`

**Use cases:**
- `RegisterUser` — cadastro com validação de email único e hash de senha
- `AuthenticateUser` — login com geração de JWT
- `IdentityService#resolve_identity` — valida token JWT e retorna `CurrentUser`

### Orders

Responsável pelo ciclo de vida dos pedidos.

**Estados:** `pending` → `confirmed` → `shipped` → `delivered` / `cancelled`

**Use cases:**
- `CreateOrder` — cria pedido e publica evento `OrderCreated`
- `CancelOrder` — cancela pedido respeitando transições válidas
- `ListOrders` — lista filtrada por role (customer vê os seus, seller vê da loja, admin vê todos)
- `FindOrder` — busca individual com verificação de acesso

### Payments

Responsável pelo processamento de pagamentos.

**Estados:** `pending` → `paid` / `failed`

**Use cases:**
- `CreatePayment` — criado automaticamente via evento `OrderCreated`
- `SimulateWebhook` — simula retorno do gateway (`paid` ou `failed`)

---

## Fluxo de Eventos

```
POST /api/v1/orders
  └─► CreateOrder
        ├─► Salva Order (status: pending)
        └─► Publica OrderCreated
              └─► [Sidekiq] OrderCreatedHandler
                    └─► CreatePayment
                          └─► Salva Payment (status: pending)

POST /api/v1/webhooks/payments/:id/simulate { status: "paid" }
  └─► SimulateWebhook
        ├─► Atualiza Payment (status: paid)
        └─► Publica PaymentProcessed
              └─► [Sidekiq] PaymentProcessedHandler
                    └─► Order#confirm
                          └─► Salva Order (status: confirmed)
```

---

## Instalação e Configuração

### Pré-requisitos

- Docker e Docker Compose

### Setup completo

```bash
git clone <repo>
cd modular_api
make setup
```

O comando `make setup` executa:
1. Build da imagem Docker
2. Sobe o banco de dados
3. Roda migrations
4. Popula o banco com dados de seed

### Subir o ambiente

```bash
make start
```

Isso sobe três serviços:
- `app` — Rails API na porta 3000
- `worker` — Sidekiq para processamento de jobs
- `db` — PostgreSQL
- `redis` — Redis para fila do Sidekiq

---

## Variáveis de Ambiente

| Variável | Descrição | Padrão |
|---|---|---|
| `DATABASE_HOST` | Host do PostgreSQL | `db` |
| `DATABASE_USER` | Usuário do PostgreSQL | `postgres` |
| `DATABASE_PASSWORD` | Senha do PostgreSQL | `password` |
| `REDIS_URL` | URL do Redis | `redis://redis:6379/0` |
| `JWT_SECRET` | Secret para assinar JWT | definido em credentials |

O `JWT_SECRET` é lido via `Rails.application.credentials.jwt_secret` com fallback para `ENV["JWT_SECRET"]`.

---

## Comandos

```bash
make setup          # build + migrations + seed
make start          # sobe todos os serviços
make stop           # para os serviços
make bash           # abre shell no container app
make db_seed        # roda o seed novamente
```

---

## API Reference

A documentação interativa completa está disponível em:

```
http://localhost:3000/api-docs
```

### Endpoints

#### Auth

| Método | Endpoint | Descrição | Auth |
|---|---|---|---|
| POST | `/api/v1/auth/login` | Autenticar usuário | ❌ |

#### Orders

| Método | Endpoint | Descrição | Auth |
|---|---|---|---|
| GET | `/api/v1/orders` | Listar orders do usuário | ✅ |
| POST | `/api/v1/orders` | Criar order | ✅ |
| GET | `/api/v1/orders/:id` | Buscar order | ✅ |
| PATCH | `/api/v1/orders/:id/cancel` | Cancelar order | ✅ |
| GET | `/api/v1/orders/:id/payment` | Consultar pagamento | ✅ |

#### Webhooks

| Método | Endpoint | Descrição | Auth |
|---|---|---|---|
| POST | `/api/v1/webhooks/payments/:id/simulate` | Simular retorno do gateway | ❌ |

---

## Autenticação

A API usa **JWT Bearer Token**. Para autenticar, inclua o header em todas as requisições protegidas:

```
Authorization: Bearer <token>
```

### Obter token

```bash
curl -X POST http://localhost:3000/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email": "customer1@example.com", "password": "password123"}'
```

### Usuários do Seed

| Role | Email | Senha |
|---|---|---|
| Admin | admin@example.com | password123 |
| Seller 1 (Loja Alpha) | seller1@example.com | password123 |
| Seller 2 (Loja Beta) | seller2@example.com | password123 |
| Customer 1 | customer1@example.com | password123 |
| Customer 2 | customer2@example.com | password123 |

### Regras de autorização

| Ação | Admin | Seller | Customer |
|---|---|---|---|
| Listar orders | Todas | Da sua loja | Suas próprias |
| Ver order | Qualquer | Da sua loja | Sua própria |
| Criar order | ✅ | ❌ | ✅ |
| Cancelar order | Qualquer | Da sua loja | Sua própria |

---

## Testes

```bash
# Todos os testes
bundle exec rspec

# Com documentação
bundle exec rspec --format documentation

# Contexto específico
bundle exec rspec spec/contexts/orders
bundle exec rspec spec/requests
```

### Estrutura dos testes

```
spec/
├── contexts/
│   ├── identity/
│   │   ├── application/commands/authenticate_user_spec.rb
│   │   ├── application/commands/register_user_spec.rb
│   │   ├── domain/entities/user_spec.rb
│   │   └── infrastructure/repositories/user_repository_spec.rb
│   └── orders/
│       ├── application/commands/cancel_order_spec.rb
│       ├── application/commands/create_order_spec.rb
│       ├── application/policies/order_access_policy_spec.rb
│       ├── application/queries/list_orders_spec.rb
│       ├── domain/entities/order_spec.rb
│       ├── domain/value_objects/order_status_spec.rb
│       └── infrastructure/repositories/order_repository_spec.rb
├── requests/
│   └── api/v1/
│       ├── orders_spec.rb
│       ├── sessions_spec.rb
│       └── webhooks_spec.rb
├── factories/
│   ├── users.rb
│   └── stores.rb
└── support/
    └── helpers/
        ├── order_helpers.rb
        └── auth_helpers.rb
```

### Pirâmide de testes

| Camada | % | Característica |
|---|---|---|
| Domain | ~60% | Sem Rails, sem banco, ultra rápido |
| Application | ~25% | Com doubles de repositório |
| Infrastructure | ~10% | Com banco real |
| Request/E2E | ~5% | Smoke tests de integração |

---

## Cobertura de Código

```bash
bundle exec rspec
cat coverage/.last_run.json
```

| Métrica | Resultado |
|---|---|
| Line Coverage | 98.39% |
| Branch Coverage | 91.0% |

---

## Documentação Interativa

A documentação OpenAPI é gerada automaticamente a partir dos request specs:

```bash
OPENAPI=1 bundle exec rspec spec/requests
```

Acessa em: `http://localhost:3000/api-docs`

Para regenerar após adicionar novos endpoints:

```bash
OPENAPI=1 bundle exec rspec spec/requests
# reinicia o servidor para recarregar o yaml
```

---

## Decisões Arquiteturais

### Por que Modular Monolith e não Microserviços?

Microserviços adicionam complexidade operacional significativa (deployment, latência de rede, transações distribuídas) sem benefício real em estágios iniciais. O Modular Monolith oferece os mesmos benefícios de separação de responsabilidades com a simplicidade operacional de um monolito. Quando necessário, os contextos podem ser extraídos para serviços independentes com esforço mínimo.

### Por que Dry::Monads::Result?

Torna o fluxo de erros explícito e tipado. Use cases retornam `Success(value)` ou `Failure(:reason)` — sem `rescue` espalhado pelos controllers, sem exceções para controle de fluxo. O pattern matching do Ruby 3+ (`in Success(data)`) torna o código nos controllers declarativo e legível.

### Por que Domain Events + Sidekiq?

Desacopla o fluxo de negócio entre contextos sem criar dependência direta. O `Orders` context não conhece `Payments` — apenas publica um evento. O processamento assíncrono via Sidekiq garante que a criação do pedido não falha por problemas no processamento do pagamento.

### Por que Repository Pattern?

Isola completamente o domain das preocupações de persistência. A entidade `Order` não sabe que existe um banco de dados. Isso permite testar toda a lógica de negócio sem banco (com doubles), e trocar o mecanismo de persistência sem tocar no domain.