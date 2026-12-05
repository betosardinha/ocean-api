# frozen_string_literal: true

unless ENV["COVERAGE"] == "false"
  require "simplecov"
  require "undercover/simplecov_formatter"

  SimpleCov::Formatter::Undercover.output_filename = "undercover.json"
  SimpleCov.formatters = [
    SimpleCov::Formatter::HTMLFormatter,
    SimpleCov::Formatter::Undercover
  ]

  SimpleCov.start do
    skip %r{^/spec/}
    skip "lib/ocean/api/version.rb"
    cover "lib/**/*.rb"
    enable_coverage :branch
  end
end

require "ocean/api"
require "factory_bot"

require_relative "support/database"
require_relative "support/parameters"
require_relative "support/services"
require_relative "support/controllers"
require_relative "support/schemas"

FactoryBot.find_definitions

RSpec.configure do |config|
  config.include FactoryBot::Syntax::Methods

  config.example_status_persistence_file_path = ".rspec_status"
  config.disable_monkey_patching!

  config.expect_with :rspec do |c|
    c.syntax = :expect
  end

  config.around do |example|
    ActiveRecord::Base.transaction do
      example.run
      raise ActiveRecord::Rollback
    end
  end
end
