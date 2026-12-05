# Ocean::Api

[![CI](https://github.com/betosardinha/ocean-api/actions/workflows/main.yml/badge.svg?branch=main)](https://github.com/betosardinha/ocean-api/actions/workflows/main.yml)
[![Version](https://img.shields.io/github/v/tag/betosardinha/ocean-api?label=version)](https://github.com/betosardinha/ocean-api/tags)
[![Ruby](https://img.shields.io/badge/dynamic/yaml?url=https://raw.githubusercontent.com/betosardinha/ocean-api/main/.ruby-version&query=%24&label=ruby&color=CC342D&logo=ruby)](https://www.ruby-lang.org)
[![License](https://img.shields.io/github/license/betosardinha/ocean-api)](LICENSE)

Shared conventions for Rails JSON APIs: prefixed public IDs, a response envelope, strong-parameters form objects, service objects, JSON error handling and OpenAPI schemas for API specs.

## Requirements

- Ruby 4.0+
- Rails 8.1
- active_model_serializers 0.10

## Installation

Add the gem to your Gemfile, pinned to a release tag:

```ruby
gem "ocean-api", github: "betosardinha/ocean-api", tag: "v0.1.0"
```

Then run `bundle install`. In a Rails app the gem sets `Ocean::Api::Serializers::EnvelopeAdapter` as the default ActiveModelSerializers adapter, so no initializer is needed.

## Public IDs

Models expose a prefixed, URL-safe ID instead of their raw UUID. The model's `id` must be a UUID (for example `create_table :users, id: :uuid` on PostgreSQL).

```ruby
class ApplicationRecord < ActiveRecord::Base
  primary_abstract_class
  include Ocean::Api::PublicIdentifiable
end

class User < ApplicationRecord
  public_prefix :user
end
```

```ruby
user.id        # => "0193a5f2-7c4e-7b1a-9d3f-2e8c4b6a1f05"
user.public_id # => "user_AZOl8nxOexqdPy6MS2ofBQ"

User.find_by_public_id!("user_AZOl8nxOexqdPy6MS2ofBQ") # => #<User ...>
```

`find_by_public_id!` raises `Ocean::Api::PublicIdNotFound` when the token is missing, malformed, has another model's prefix or matches no record. It is a subclass of `ActiveRecord::RecordNotFound`, so [error handling](#error-handling) renders it as a 404.

Calling `public_id` on a model without `public_prefix` raises `Ocean::Api::MissingPublicPrefix`, and on a model whose `id` is not a UUID raises `Ocean::Api::NonUuidPrimaryKey`.

## Serializers

Inherit from `RecordSerializer` to expose the public ID as `id`:

```ruby
class UserSerializer < Ocean::Api::Serializers::RecordSerializer
  attributes :name
end
```

Rendering a record wraps it in an envelope with its ID and type:

```ruby
render json: user
```

```json
{
  "id": "user_AZOl8nxOexqdPy6MS2ofBQ",
  "type": "user",
  "data": {
    "id": "user_AZOl8nxOexqdPy6MS2ofBQ",
    "name": "Ada"
  }
}
```

Rendering a collection returns a list:

```ruby
render json: User.all
```

```json
{
  "type": "list",
  "data": [
    { "id": "user_AZOl8nxOexqdPy6MS2ofBQ", "name": "Ada" }
  ]
}
```

## Parameters

`Ocean::Api::Parameters` turns request params into a validated object. Declare attributes like an ActiveModel model; only declared attributes are permitted.

```ruby
class AddressParams < Ocean::Api::Parameters
  attribute :city, :string

  validates :city, presence: true
end

class ItemParams < Ocean::Api::Parameters
  attribute :sku, :string
  attribute :quantity, :integer

  validates :quantity, numericality: { greater_than: 0 }
end

class OrderParams < Ocean::Api::Parameters
  attribute :note, :string
  attribute :tags, permit: []
  attribute :address, AddressParams
  attribute :items, [ ItemParams ]

  validates :note, presence: true
end
```

- **Scalars** (`:string`, `:integer`, …) are cast by ActiveModel.
- **Arrays and hashes** need their strong-parameters shape in `permit:`: `permit: []` for an array of scalars, `permit: [ :source, :campaign ]` for a hash with those keys.
- **Nested objects** use another `Parameters` class, or an array of one. They are permitted, cast and validated together with the parent.

`build!` permits, casts and validates in one step, and raises `ActiveModel::ValidationError` when the input is invalid. It accepts `ActionController::Parameters` or a plain hash.

```ruby
order_params = OrderParams.build!(params.require(:order))

order_params.note                 # => "Leave at the door"
order_params.address.city         # => "Lisbon"
order_params.items.first.quantity # => 2
```

Errors on nested objects keep their path, such as `address.city` or `items[1].quantity`.

## Services

Subclass `Ocean::Api::BaseService`, take arguments as keywords and implement `#perform`:

```ruby
class CreateOrder < Ocean::Api::BaseService
  def initialize(user:, params:)
    @user = user
    @params = params
  end

  def perform
    @user.orders.create!(note: @params.note, city: @params.address&.city)
  end
end

CreateOrder.perform(user: current_user, params: order_params)
```

A subclass that does not implement `#perform` raises `Ocean::Api::MissingImplementation`.

## Error handling

Include `Ocean::Api::ErrorHandling` in your base controller:

```ruby
class ApplicationController < ActionController::API
  include Ocean::Api::ErrorHandling
end
```

It renders these exceptions as JSON:

| Exception | Status | `code` |
| --- | --- | --- |
| `ActiveModel::ValidationError`, `ActiveRecord::RecordInvalid` | 422 | `validation_failed` |
| `ActiveRecord::RecordNotFound` (including `Ocean::Api::PublicIdNotFound`) | 404 | `not_found` |
| `ActiveRecord::RecordNotUnique` | 409 | `conflict` |
| `ActionController::ParameterMissing` | 400 | `parameter_missing` |
| `ActionDispatch::Http::Parameters::ParseError` | 400 | `invalid_json` |

Every error has the same shape. Validation errors list one entry per attribute; other errors return an empty `errors` list.

```json
{
  "type": "error",
  "code": "validation_failed",
  "message": "Validation failed",
  "errors": [
    { "attribute": "note", "code": "blank", "message": "Note can't be blank" },
    { "attribute": "address.city", "code": "blank", "message": "Address city can't be blank" }
  ]
}
```

Other exceptions are not rescued and keep Rails' default behavior.

## Putting it together

A controller that uses all of the above:

```ruby
class OrdersController < ApplicationController
  def show
    render json: Order.find_by_public_id!(params[:id])
  end

  def create
    order = CreateOrder.perform(user: current_user, params: OrderParams.build!(params.require(:order)))

    render json: order, status: :created
  end
end
```

## API specs

`Ocean::Api::Schemas` describes the envelope and error body as OpenAPI schemas, for request specs with tools such as [rswag](https://github.com/rswag/rswag).

Describe your resource's `data` with a class whose instances respond to `schema`. Include `id`, since `RecordSerializer` adds it to `data`:

```ruby
class UserSchema
  def schema
    {
      type: "object",
      properties: {
        id: { type: "string", example: "user_AZOl8nxOexqdPy6MS2ofBQ" },
        name: { type: "string" }
      },
      required: %w[id name],
      additionalProperties: false
    }
  end
end
```

Wrap it with `RecordSchema` or `ListSchema`, and use `ErrorSchema` for errors:

```ruby
# spec/swagger_helper.rb
config.openapi_specs = {
  "v1/swagger.yaml" => {
    openapi: "3.0.1",
    info: { title: "API V1", version: "v1" },
    components: {
      schemas: {
        user: Ocean::Api::Schemas::RecordSchema.build(UserSchema.new),
        users: Ocean::Api::Schemas::ListSchema.build(UserSchema.new),
        error: Ocean::Api::Schemas::ErrorSchema.new.schema
      }
    }
  }
}
```

```ruby
# spec/requests/users_spec.rb
require "swagger_helper"

RSpec.describe "Users", type: :request do
  path "/users/{id}" do
    get "Shows a user" do
      parameter name: :id, in: :path, type: :string

      response "200", "user found" do
        schema "$ref" => "#/components/schemas/user"

        let(:id) { create(:user).public_id }

        run_test!
      end

      response "404", "user not found" do
        schema "$ref" => "#/components/schemas/error"

        let(:id) { "user_unknown" }

        run_test!
      end
    end
  end
end
```

## Development

Everything runs in Docker through the Makefile:

```sh
make build                                        # build the dev image
make test                                         # specs and RuboCop
make spec                                         # specs only
make spec file=spec/ocean/api/parameters_spec.rb  # one file (or file:line)
make lint                                         # RuboCop only
make console                                      # IRB with the gem loaded
make clean                                        # remove containers and the bundle volume
```

Specs require 100% line and branch coverage. Running a single file skips the coverage check.

## Releasing

1. Set `VERSION` in `lib/ocean/api/version.rb`.
2. In `CHANGELOG.md`, add a heading for the version under `## [Unreleased]`.
3. Commit, then tag and push: `git tag vX.Y.Z && git push origin vX.Y.Z`.
4. Update the `tag:` in the apps that use the gem.

## Maintainers

[Alberto Sardinha](https://github.com/betosardinha)

## License

Available under the [MIT License](LICENSE).
