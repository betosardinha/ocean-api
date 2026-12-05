# frozen_string_literal: true

RSpec.describe Ocean::Api::Schemas::RecordSchema do
  subject(:schemer) { JSONSchemer.schema(described_class.build(UserSchema.new).deep_stringify_keys) }

  let(:user) { create(:user) }
  let(:serializer) { Ocean::Api::Serializers::RecordSerializer.new(user) }
  let(:json) { JSON.parse(Ocean::Api::Serializers::EnvelopeAdapter.new(serializer).serializable_hash.to_json) }

  it "nests the data schema" do
    expect(described_class.build(UserSchema.new).dig(:properties, :data)).to eq(UserSchema.new.schema)
  end

  it "matches the envelope adapter output" do
    expect(schemer).to be_valid(json)
  end

  it "rejects extra properties" do
    expect(schemer).not_to be_valid(json.merge("extra" => 1))
  end
end
