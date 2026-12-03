# frozen_string_literal: true

RSpec.describe Ocean::Api::Serializers::RecordSerializer do
  subject(:serializer) { described_class.new(user) }

  let(:user) { create(:user) }

  it "uses the public_id as id" do
    expect(serializer.attributes).to eq(id: user.public_id)
  end

  it "uses the singular model name as type" do
    expect(serializer.type).to eq("user")
  end
end
