# frozen_string_literal: true

RSpec.describe Ocean::Api::Schemas::ListSchema do
  subject(:schemer) { JSONSchemer.schema(described_class.build(UserSchema.new).deep_stringify_keys) }

  let(:users) { create_list(:user, 2) }
  let(:serializer) do
    ActiveModel::Serializer::CollectionSerializer.new(users, serializer: Ocean::Api::Serializers::RecordSerializer)
  end
  let(:json) { JSON.parse(Ocean::Api::Serializers::EnvelopeAdapter.new(serializer).serializable_hash.to_json) }

  it "uses the data schema for each item" do
    expect(described_class.build(UserSchema.new).dig(:properties, :data, :items)).to eq(UserSchema.new.schema)
  end

  it "matches the envelope adapter output" do
    expect(schemer).to be_valid(json)
  end

  it "rejects a type other than list" do
    expect(schemer).not_to be_valid(json.merge("type" => "invalid"))
  end
end
