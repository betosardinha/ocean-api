# frozen_string_literal: true

RSpec.describe Ocean::Api::Schemas::ErrorSchema do
  subject(:schemer) { JSONSchemer.schema(described_class.new.schema.deep_stringify_keys) }

  let(:user) { build(:user).tap { it.errors.add(:id, :blank) } }
  let(:json) do
    JSON.parse(
      Ocean::Api::Serializers::ErrorSerializer.new(
        code: "validation_failed",
        message: "Validation failed",
        errors: user.errors
      ).to_json
    )
  end

  it "matches the error serializer output" do
    expect(schemer).to be_valid(json)
  end

  it "rejects a type other than error" do
    expect(schemer).not_to be_valid(json.merge("type" => "invalid"))
  end
end
