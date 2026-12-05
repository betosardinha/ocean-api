# frozen_string_literal: true

require "json_schemer"

class UserSchema
  def schema
    {
      type: "object",
      properties: properties,
      required: required,
      additionalProperties: false
    }
  end

  def required
    %w[id]
  end

  def properties
    { id: { type: "string", nullable: false } }
  end
end
