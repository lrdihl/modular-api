source "https://rubygems.org"

gem "rails", "~> 8.1.3"
gem "pg", "~> 1.1"
gem "puma", ">= 5.0"
gem "bcrypt"
gem "tzinfo-data", platforms: %i[ windows jruby ]
gem "solid_cache"
# gem "solid_queue"
gem "sidekiq"
gem "bootsnap", require: false
gem "kamal", require: false
gem "thruster", require: false
gem 'dry-monads'
gem 'dry-validation'
gem 'jwt'
gem 'interactor'

group :development, :test do
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"
  gem "brakeman", require: false
  gem "rubocop-rails-omakase", require: false
  gem 'rspec-rails'
  gem 'factory_bot_rails'
  gem 'shoulda-matchers'
  gem 'database_cleaner-active_record'
  gem 'faker'
  gem 'simplecov', require: false
  gem "rspec-openapi"
end