# frozen_string_literal: true

require "base64"
require "active_support"
require "active_support/concern"
require "active_record"
require "active_model_serializers"
require "action_controller/metal/strong_parameters"

require_relative "api/version"
require_relative "api/errors"
require_relative "api/public_identifiable"
require_relative "api/serializers/envelope_adapter"
require_relative "api/serializers/record_serializer"
require_relative "api/serializers/error_serializer"
require_relative "api/parameters"
require_relative "api/base_service"
require_relative "api/error_handling"
require_relative "api/schemas/error_schema"
require_relative "api/schemas/record_schema"
require_relative "api/schemas/list_schema"

# simplecov:disable
require_relative "api/railtie" if defined?(Rails::Railtie)
# simplecov:enable

module Ocean
  module Api
  end
end
