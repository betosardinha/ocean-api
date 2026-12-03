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
    track_files "lib/**/*.rb"
    enable_coverage :branch
  end
end

require "ocean/api"

RSpec.configure do |config|
  # Enable flags like --only-failures and --next-failure
  config.example_status_persistence_file_path = ".rspec_status"

  # Disable RSpec exposing methods globally on `Module` and `main`
  config.disable_monkey_patching!

  config.expect_with :rspec do |c|
    c.syntax = :expect
  end
end
