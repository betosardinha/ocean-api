# frozen_string_literal: true

require "base64"
require "active_support"
require "active_support/concern"
require "active_record"

require_relative "api/version"
require_relative "api/errors"
require_relative "api/public_identifiable"
# require_relative "api/railtie" if defined?(Rails::Railtie)

module Ocean
  module Api
  end
end
