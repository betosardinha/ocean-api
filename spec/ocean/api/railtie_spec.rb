# frozen_string_literal: true

require "rails"
require "ocean/api/railtie"

RSpec.describe Ocean::Api::Railtie do
  around do |example|
    original_adapter = ActiveModelSerializers.config.adapter
    example.run
  ensure
    ActiveModelSerializers.config.adapter = original_adapter
  end

  context "when the initializer is ocean-api.envelope_adapter" do
    let(:initializer) do
      described_class.instance.initializers.find { |i| i.name == "ocean-api.envelope_adapter" }
    end

    it "sets the envelope adapter as the default AMS adapter" do
      initializer.run

      expect(ActiveModelSerializers.config.adapter).to eq(Ocean::Api::Serializers::EnvelopeAdapter)
    end
  end
end
