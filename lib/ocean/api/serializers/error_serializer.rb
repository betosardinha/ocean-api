# frozen_string_literal: true

module Ocean
  module Api
    module Serializers
      class ErrorSerializer
        def initialize(code:, message:, errors: [])
          @code = code
          @message = message
          @errors = errors
        end

        def as_json(*)
          {
            type: "error",
            code: @code,
            message: @message,
            errors: @errors.map do |error|
              { attribute: error.attribute, code: error_code(error), message: error.full_message }
            end
          }
        end

        private def error_code(error)
          error.type.is_a?(Symbol) ? error.type : :invalid
        end
      end
    end
  end
end
