# frozen_string_literal: true

module Ocean
  module Api
    module ErrorHandling
      extend ActiveSupport::Concern

      included do
        rescue_from ActiveModel::ValidationError, with: :handle_validation_error
        rescue_from ActiveRecord::RecordInvalid, with: :handle_record_invalid
        rescue_from ActiveRecord::RecordNotFound, with: :handle_not_found
        rescue_from ActiveRecord::RecordNotUnique, with: :handle_not_unique
        rescue_from ActionController::ParameterMissing, with: :handle_parameter_missing
        rescue_from ActionDispatch::Http::Parameters::ParseError, with: :handle_parse_error
      end

      private def handle_validation_error(exception)
        render_error(
          :unprocessable_content,
          code: "validation_failed",
          message: "Validation failed",
          errors: exception.model.errors
        )
      end

      private def handle_record_invalid(exception)
        render_error(
          :unprocessable_content,
          code: "validation_failed",
          message: "Validation failed",
          errors: exception.record.errors
        )
      end

      private def handle_not_found
        render_error(:not_found, code: "not_found", message: "Resource not found")
      end

      private def handle_not_unique
        render_error(:conflict, code: "conflict", message: "Resource already exists")
      end

      private def handle_parameter_missing(exception)
        render_error(:bad_request, code: "parameter_missing", message: "Missing parameter: #{exception.param}")
      end

      private def handle_parse_error
        render_error(:bad_request, code: "invalid_json", message: "Request body is not valid JSON")
      end

      private def render_error(status, **)
        render status:, json: Serializers::ErrorSerializer.new(**)
      end
    end
  end
end
