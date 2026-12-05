# frozen_string_literal: true

require "action_controller"

class AddressParams < Ocean::Api::Parameters
  attribute :city, :string

  validates :city, presence: true
end

class LikeParams < Ocean::Api::Parameters
  attribute :type, :integer
  attribute :quantity, :integer

  validates :quantity, numericality: { greater_than: 0 }
end

class UserParams < Ocean::Api::Parameters
  attribute :name, :string
  attribute :posts, permit: []
  attribute :address, AddressParams
  attribute :likes, [ LikeParams ]

  validates :name, presence: true
end
