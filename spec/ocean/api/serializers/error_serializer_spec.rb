# frozen_string_literal: true

RSpec.describe Ocean::Api::Serializers::ErrorSerializer do
  subject(:result) { described_class.new(code:, message:, errors:).as_json }

  let(:user) { build(:user) }
  let(:code) { "not_found" }
  let(:message) { "Not found" }
  let(:errors) { user.errors }

  context "when no errors are given" do
    subject(:result) { described_class.new(code:, message:).as_json }

    it "defaults to an empty list" do
      expect(result).to eq(type: "error", code: "not_found", message: "Not found", errors: [])
    end
  end

  context "when the class has errors added with a symbol" do
    before { user.errors.add(:id, :blank) }

    it "serializes errors" do
      expect(result[:errors]).to eq([ { attribute: :id, code: :blank, message: "Id can't be blank" } ])
    end
  end

  context "when the class has errors added with a string" do
    before { user.errors.add(:base, "Card was declined") }

    it "falls back to :invalid when the error was added with a string" do
      expect(result[:errors]).to eq([ { attribute: :base, code: :invalid, message: "Card was declined" } ])
    end
  end
end
