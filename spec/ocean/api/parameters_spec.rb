# frozen_string_literal: true

RSpec.describe Ocean::Api::Parameters do
  subject(:user) { UserParams.build!(ActionController::Parameters.new(input)) }

  let(:input) do
    {
      name: "Test User",
      posts: %w[post1 post2],
      address: { city: "New York" },
      likes: [ { type: 1, quantity: 2 } ],
      unknown: "test"
    }
  end

  describe ".permitted_attributes" do
    let(:permitted_attributes) do
      [
        "name",
        { "posts" => [] },
        { "address" => [ "city" ] },
        { "likes" => [ "type", "quantity" ] }
      ]
    end

    it "builds the permit list" do
      expect(UserParams.permitted_attributes).to eq(permitted_attributes)
    end
  end

  describe ".build!" do
    it "casts attributes" do
      expect(user.likes.first.type).to eq(1)
    end

    it "drops unknown keys" do
      expect(user.attributes).not_to have_key("unknown")
    end

    it "keeps attributes declared with permit" do
      expect(user.posts).to eq(%w[post1 post2])
    end

    it "casts nested objects to their class" do
      expect(user.address).to have_attributes(class: AddressParams, city: "New York")
    end

    it "casts each item of a nested array" do
      expect(user.likes).to all(be_a(LikeParams))
    end

    context "when a scalar attribute is invalid" do
      let(:input) { super().merge(name: "") }

      it "raises a validation error" do
        expect { user }.to raise_error(ActiveModel::ValidationError, /Name can't be blank/)
      end
    end

    context "when a nested object is invalid" do
      let(:input) { super().merge(address: { city: "" }) }

      it "raises a validation error" do
        expect { user }.to raise_error(ActiveModel::ValidationError, /Address city can't be blank/)
      end
    end

    context "when an item of a nested array is invalid" do
      let(:input) { super().merge(likes: [ { type: 1, quantity: 2 }, { type: 2, quantity: 0 } ]) }

      it "raises a validation error" do
        expect { user }.to raise_error(ActiveModel::ValidationError, /Likes\[1\] quantity must be greater than 0/)
      end
    end

    context "when a nested object is missing" do
      let(:input) { super().except(:address) }

      it "leaves it nil" do
        expect(user.address).to be_nil
      end
    end

    context "when params is a plain hash" do
      subject(:user) { UserParams.build!(input) }

      it "builds the parameters" do
        expect(user).to have_attributes(name: "Test User", posts: %w[post1 post2])
      end
    end

    context "when params is nil" do
      subject(:user) { UserParams.build!(nil) }

      it "raises a validation error" do
        expect { user }.to raise_error(ActiveModel::ValidationError, /Name can't be blank/)
      end
    end
  end

  context "when a nested object is assigned as nil" do
    it "keeps it nil" do
      expect(UserParams.new(address: nil).address).to be_nil
    end
  end

  context "when a nested object is assigned as an instance" do
    let(:address) { AddressParams.new(city: "São Paulo") }

    it "keeps it as is" do
      expect(UserParams.new(address:).address).to be(address)
    end
  end
end
