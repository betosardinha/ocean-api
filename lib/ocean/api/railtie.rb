# frozen_string_literal: true

require "active_model_serializers"
require_relative "serializers/envelope_adapter"

module Ocean
  class Railtie < Rails::Railtie
    initializer "ocean-api.envelope_adapter" do
      ActiveModelSerializers.config.adapter = Ocean::Api::Serializers::EnvelopeAdapter
    end
  end
end
