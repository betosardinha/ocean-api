# frozen_string_literal: true

module Ocean
  module Api
    module Schemas
      class RecordSchema
        def self.build(data_schema)
          {
            type: "object",
            properties: {
              id: { type: "string" },
              type: { type: "string" },
              data: data_schema.schema
            },
            required: %w[id type data],
            additionalProperties: false
          }
        end
      end
    end
  end
end
