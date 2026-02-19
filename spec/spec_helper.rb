require 'simplecov'

SimpleCov.start 'rails' do
  enable_coverage :branch

  add_filter '/spec/'
  add_filter '/config/'
  add_filter '/db/'

  add_group 'Domain',         'app/contexts/**/domain'
  add_group 'Application',    'app/contexts/**/application'
  add_group 'Infrastructure', 'app/contexts/**/infrastructure'
  add_group 'Controllers',    'app/controllers'
  add_group 'Serializers',    'app/api'

  minimum_coverage 80

  formatter SimpleCov::Formatter::SimpleFormatter
end

RSpec.configure do |config|
  config.expect_with :rspec do |expectations|
    expectations.include_chain_clauses_in_custom_matcher_descriptions = true
  end

  config.mock_with :rspec do |mocks|
    mocks.verify_partial_doubles = true
  end

  config.shared_context_metadata_behavior = :apply_to_host_groups
end