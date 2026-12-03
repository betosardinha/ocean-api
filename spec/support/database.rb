# frozen_string_literal: true

ActiveRecord::Base.establish_connection(adapter: "sqlite3", database: ":memory:")
ActiveRecord::Migration.verbose = false

ActiveRecord::Schema.define do
  create_table :users, id: :string
  create_table :posts, id: :string
  create_table :likes, id: :string
end

class ApplicationRecord < ActiveRecord::Base
  self.abstract_class = true
  include Ocean::Api::PublicIdentifiable
  before_create { self.id ||= SecureRandom.uuid }
end

class User < ApplicationRecord
  public_prefix :user
end

class Post < ApplicationRecord
  public_prefix :post
end

class Like < ApplicationRecord
end
