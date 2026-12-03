# frozen_string_literal: true

RSpec.describe Ocean::Api::Serializers::EnvelopeAdapter do
  subject(:result) { described_class.new(serializer).serializable_hash }

  let(:user) { create(:user) }

  context "with a single record" do
    let(:serializer) { Ocean::Api::Serializers::RecordSerializer.new(user) }

    it "wraps it with id and type" do
      expect(result).to eq(id: user.public_id, type: "user", data: { id: user.public_id })
    end
  end

  context "with a collection" do
    let(:users) { create_list(:user, 2) }
    let(:serializer) do
      ActiveModel::Serializer::CollectionSerializer.new(users, serializer: Ocean::Api::Serializers::RecordSerializer)
    end

    it "wraps it as a list" do
      expect(result).to eq(type: "list", data: users.map { |u| { id: u.public_id } })
    end
  end

  context "when the serializer does not inherit from RecordSerializer" do
    let(:serializer) { Class.new(ActiveModel::Serializer) { attribute :id }.new(user) }

    it "falls back to the model name for type" do
      expect(result).to eq(id: user.id, type: "user", data: { id: user.id })
    end
  end
end
