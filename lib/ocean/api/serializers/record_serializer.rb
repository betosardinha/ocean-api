# frozen_string_literal: true

module Ocean
  module Api
    module Serializers
      class RecordSerializer < ActiveModel::Serializer
        attribute :id

        def id
          object.public_id
        end

        def type
          object.model_name.singular
        end
      end
    end
  end
end
