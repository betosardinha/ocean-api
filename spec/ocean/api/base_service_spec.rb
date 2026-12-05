# frozen_string_literal: true

RSpec.describe Ocean::Api::BaseService do
  describe ".perform" do
    it "builds the service with the arguments" do
      expect(TestService.perform(name: "Ana")).to eq("Test Ana")
    end
  end

  describe "#perform" do
    it "must be implemented by subclasses" do
      expect { described_class.new.perform }.to raise_error(
        Ocean::Api::MissingImplementation, /must implement #perform/
      )
    end
  end
end
