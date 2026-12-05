# frozen_string_literal: true

RSpec.describe Ocean::Api::PublicIdentifiable do
  describe ".public_prefix" do
    it "stores the prefix as a string" do
      expect(User.public_id_prefix).to eq("user")
    end

    it "keeps prefixes separate per model" do
      expect(Post.public_id_prefix).to eq("post")
    end

    context "when class does not have a public_id_prefix" do
      it "returns nil" do
        expect(Like.public_id_prefix).to be_nil
      end
    end
  end

  describe "#public_id" do
    it "is nil for an unsaved record" do
      expect(build(:user).public_id).to be_nil
    end

    it "is different for each record" do
      first, second = create_list(:user, 2)
      expect(first.public_id).not_to eq(second.public_id)
    end

    context "when class does not have a public_id_prefix" do
      let(:like) { create(:like) }

      it "raises Ocean::Api::MissingPublicPrefix" do
        expect { like.public_id }.to raise_error(Ocean::Api::MissingPublicPrefix)
      end
    end

    context "when id is not a uuid format" do
      let(:user) { create(:user, id: "12345") }

      it "raises Ocean::Api::NonUuidPrimaryKey" do
        expect { user.public_id }.to raise_error(Ocean::Api::NonUuidPrimaryKey)
      end
    end
  end

  describe ".find_by_public_id!" do
    subject(:find_user) { User.find_by_public_id!(token) }

    let!(:user) { create(:user) }
    let(:token) { user.public_id }

    it { expect(find_user).to eq(user) }

    context "when class does not have a public_id_prefix" do
      subject(:find_like) { Like.find_by_public_id!(token) }

      it "raises Ocean::Api::MissingPublicPrefix" do
        expect { find_like }.to raise_error(Ocean::Api::MissingPublicPrefix)
      end
    end

    context "when the token is nil" do
      let(:token) { nil }

      it { expect { find_user }.to raise_error(Ocean::Api::PublicIdNotFound) }
    end

    context "when the token is blank" do
      let(:token) { "" }

      it { expect { find_user }.to raise_error(Ocean::Api::PublicIdNotFound) }
    end

    context "when the token is not a string" do
      let(:token) { 123 }

      it { expect { find_user }.to raise_error(Ocean::Api::PublicIdNotFound) }
    end

    context "when the prefix belongs to another model" do
      let(:token) { "sess_123" }

      it { expect { find_user }.to raise_error(Ocean::Api::PublicIdNotFound) }
    end

    context "when the token has no prefix" do
      let(:token) { "123" }

      it { expect { find_user }.to raise_error(Ocean::Api::PublicIdNotFound) }
    end

    context "when the encoded part is not valid base64" do
      let(:token) { "user_123!!" }

      it { expect { find_user }.to raise_error(Ocean::Api::PublicIdNotFound) }
    end

    context "when the encoded part is not a uuid" do
      let(:token) { "user_#{Base64.urlsafe_encode64('invalid', padding: false)}" }

      it { expect { find_user }.to raise_error(Ocean::Api::PublicIdNotFound) }
    end

    context "when no record has that id" do
      let(:token) { User.new(id: SecureRandom.uuid).public_id }

      it { expect { find_user }.to raise_error(Ocean::Api::PublicIdNotFound) }
    end
  end
end
