# frozen_string_literal: true

module Ocean
  module Api
    class Error < StandardError; end

    class MissingPublicPrefix < Error
      def initialize(model)
        super("#{model} must call public_prefix to use public_id")
      end
    end

    class NonUuidPrimaryKey < Error
      def initialize(model)
        super("#{model}#id must be a UUID to use public_id")
      end
    end

    class PublicIdNotFound < ActiveRecord::RecordNotFound
      def initialize(model, token)
        super("Couldn't find #{model} with public_id=#{token}", model, "public_id", token)
      end
    end

    class MissingImplementation < Error
      def initialize(klass, method_name)
        super("#{klass} must implement ##{method_name}")
      end
    end
  end
end
