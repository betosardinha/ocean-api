# frozen_string_literal: true

module Ocean
  module Api
    module Schemas
      class ErrorSchema
        def schema
          {
            type: "object",
            properties: properties,
            required: required,
            additionalProperties: false
          }
        end

        def required
          %w[type code message errors]
        end

        def properties
          {
            type: { type: "string", enum: [ "error" ], nullable: false },
            code: { type: "string", description: "Machine readable error code, e.g. validation_failed, not_found, conflict", nullable: false },
            message: { type: "string", description: "Human readable summary of the error", nullable: false },
            errors: {
              type: "array",
              description: "Field level errors, empty when the error is not tied to specific attributes",
              nullable: false,
              items: {
                type: "object",
                properties: {
                  attribute: { type: "string", description: "Request field the error refers to, e.g. name or address.city", nullable: false },
                  code: { type: "string", description: "Validation error type, e.g. blank, taken, invalid", nullable: false },
                  message: { type: "string", description: "Full error message for the field", nullable: false }
                },
                required: %w[attribute code message],
                additionalProperties: false
              }
            }
          }
        end
      end
    end
  end
end
