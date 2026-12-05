## [Unreleased]

## [0.1.0] - 2026-12-05

First release. Requires Ruby 4.0+ and Rails 8.1.

### Added

- `Ocean::Api::PublicIdentifiable`: prefixed public IDs for models with UUID primary keys.
- `Ocean::Api::Serializers::RecordSerializer`: base serializer that exposes the public ID and the model name.
- `Ocean::Api::Serializers::EnvelopeAdapter`: response envelope for records and collections, set as the default adapter in Rails apps.
- `Ocean::Api::Serializers::ErrorSerializer`: error body, with one entry per validation error.
- `Ocean::Api::Parameters`: form objects built on strong parameters and ActiveModel attributes.
- `Ocean::Api::BaseService`: base class for service objects.
- `Ocean::Api::ErrorHandling`: controller concern that renders common errors as JSON.
- `Ocean::Api::Schemas`: OpenAPI schemas for the envelope and error body, for rswag specs.
