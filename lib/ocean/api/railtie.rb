# frozen_string_literal: true

module Ocean
  module Api
    class Railtie < Rails::Railtie
      initializer "ocean-api.envelope_adapter" do
        ActiveModelSerializers.config.adapter = Ocean::Api::Serializers::EnvelopeAdapter
      end
    end
  end
end
