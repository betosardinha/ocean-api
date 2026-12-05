# frozen_string_literal: true

module Ocean
  module Api
    class BaseService
      def self.perform(**kwargs)
        new(**kwargs).perform
      end

      def perform
        raise Ocean::Api::MissingImplementation.new(self.class.name, :perform)
      end
    end
  end
end
