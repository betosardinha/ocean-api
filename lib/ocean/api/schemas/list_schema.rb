# frozen_string_literal: true

module Ocean
  module Api
    module Schemas
      class ListSchema
        def self.build(data_schema)
          {
            type: "object",
            properties: {
              type: { type: "string", enum: [ "list" ] },
              data: { type: "array", items: data_schema.schema }
            },
            required: %w[type data],
            additionalProperties: false
          }
        end
      end
    end
  end
end
