# frozen_string_literal: true

module Ocean
  module Api
    module PublicIdentifiable
      extend ActiveSupport::Concern

      UUID_FORMAT = /\A\h{8}-\h{4}-\h{4}-\h{4}-\h{12}\z/
      UUID_UNPACK_FORMAT = "a8a4a4a4a12"

      included do
        class_attribute :public_id_prefix, instance_writer: false
      end

      class_methods do
        def public_prefix(prefix)
          self.public_id_prefix = prefix.to_s
        end

        def find_by_public_id!(token)
          raise Ocean::Api::MissingPublicPrefix, name if public_id_prefix.blank?
          public_id_not_found!(token) unless token.is_a?(String) && token.present?

          expected_prefix = "#{public_id_prefix}_"
          public_id_not_found!(token) unless token.start_with?(expected_prefix)

          hex = decode_public_id(token.delete_prefix(expected_prefix))
          public_id_not_found!(token) unless hex&.length == 32

          find_by(id: hex_to_uuid(hex)) || public_id_not_found!(token)
        end

        private def hex_to_uuid(hex)
          hex.unpack(UUID_UNPACK_FORMAT).join("-")
        end

        private def decode_public_id(encoded)
          Base64.urlsafe_decode64(encoded).unpack1("H*")
        rescue ArgumentError
          nil
        end

        private def public_id_not_found!(token)
          raise Ocean::Api::PublicIdNotFound.new(name, token)
        end
      end

      def public_id
        return nil if id.blank?

        prefix = self.class.public_id_prefix

        raise Ocean::Api::MissingPublicPrefix, self.class.name if prefix.blank?
        raise Ocean::Api::NonUuidPrimaryKey, self.class.name unless UUID_FORMAT.match?(id.to_s)

        encoded = Base64.urlsafe_encode64([ id.delete("-") ].pack("H*"), padding: false)
        "#{prefix}_#{encoded}"
      end
    end
  end
end
