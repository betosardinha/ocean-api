# frozen_string_literal: true

source "https://rubygems.org"

gemspec

gem "rake", "~> 13.0"

group :development do
  gem "irb"
end

group :development, :test do
  # Tests
  gem "rspec-rails", "~> 8.1"

  # Linting
  gem "rubocop-rails-omakase", "~> 1.1", require: false
  gem "rubocop-rspec", "~> 3.10", require: false
end

group :test do
  # Test Database
  gem "sqlite3", "~> 2.1"

  # Coverage
  gem "simplecov", "~> 1.3", require: false
  gem "undercover", "~> 0.9", require: false
end
