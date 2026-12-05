# frozen_string_literal: true

class TestService < Ocean::Api::BaseService
  def initialize(name:)
    @name = name
  end

  def perform
    "Test #{@name}"
  end
end
