# frozen_string_literal: true

module Ocean
  module Api
    module Serializers
      class EnvelopeAdapter < ActiveModelSerializers::Adapter::Attributes
        def serializable_hash(options = nil)
          data = super

          if serializer.respond_to?(:each)
            { type: "list", data: }
          else
            { id: data[:id], type: resource_type, data: }
          end
        end

        private def resource_type
          serializer.respond_to?(:type) ? serializer.type : serializer.object.model_name.singular
        end
      end
    end
  end
end
