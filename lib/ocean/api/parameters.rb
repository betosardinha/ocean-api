# frozen_string_literal: true

module Ocean
  module Api
    class Parameters
      include ActiveModel::Model
      include ActiveModel::Attributes

      class NestedType < ActiveModel::Type::Value
        def initialize(klass, array:)
          super()
          @klass = klass
          @array = array
        end

        def cast(value)
          return if value.nil?

          @array ? Array(value).map { cast_one(it) } : cast_one(value)
        end

        private def cast_one(value)
          value.is_a?(@klass) ? value : @klass.new(value.to_h)
        end
      end

      class_attribute :permit_shapes, instance_writer: false, default: {}
      class_attribute :nested_attributes, instance_writer: false, default: []

      validate :validate_nested

      def self.attribute(name, type = nil, permit: nil, **options)
        nested = Array(type).first

        if nested.is_a?(Class) && nested <= Parameters
          permit = nested.permitted_attributes
          self.nested_attributes = nested_attributes + [ name.to_s ]
          type = NestedType.new(nested, array: type.is_a?(Array))
        end

        super(name, *type, **options)
        self.permit_shapes = permit_shapes.merge(name.to_s => permit) unless permit.nil?
      end

      def self.permitted_attributes
        attribute_names.map { |name| permit_shapes.key?(name) ? { name => permit_shapes[name] } : name }
      end

      def self.build!(params)
        params = ActionController::Parameters.new(params.to_h) unless params.is_a?(ActionController::Parameters)

        new(params.permit(*permitted_attributes)).tap(&:validate!)
      end

      private def validate_nested
        nested_attributes.each do |name|
          value = public_send(name)
          entries = value.is_a?(Array) ? value.each_with_index.map { |v, i| [ v, "#{name}[#{i}]" ] } : [ [ value, name ] ]

          entries.each do |object, path|
            next if object.nil? || object.valid?

            object.errors.each { |error| errors.import(error, attribute: "#{path}.#{error.attribute}") }
          end
        end
      end
    end
  end
end
