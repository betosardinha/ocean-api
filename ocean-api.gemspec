# frozen_string_literal: true

require_relative "lib/ocean/api/version"

Gem::Specification.new do |spec|
  spec.name = "ocean-api"
  spec.version = Ocean::Api::VERSION
  spec.authors = [ "Alberto Sardinha" ]
  spec.email = [ "alb.sardinha@gmail.com" ]

  spec.summary = "Shared conventions for Rails JSON APIs"
  spec.homepage = "https://github.com/betosardinha/ocean-api"
  spec.license = "MIT"
  spec.required_ruby_version = ">= 4.0"

  spec.metadata["homepage_uri"] = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/main/CHANGELOG.md"
  spec.metadata["rubygems_mfa_required"] = "true"

  gemspec = File.basename(__FILE__)
  spec.files = IO.popen(%w[git ls-files -z], chdir: __dir__, err: IO::NULL) do |ls|
    ls.readlines("\x0", chomp: true).reject do |f|
      (f == gemspec) ||
        f.start_with?(*%w[
          bin/
          Gemfile
          .gitignore
          .rspec
          .ruby-version
          spec/
          .github/
          .rubocop.yml
          Dockerfile.dev
          compose.dev.yml
          Makefile
        ])
    end
  end

  spec.add_dependency "actionpack", "~> 8.1"
  spec.add_dependency "activemodel", "~> 8.1"
  spec.add_dependency "active_model_serializers", "~> 0.10.16"
  spec.add_dependency "activerecord", "~> 8.1"
  spec.add_dependency "base64", "~> 0.3"
  spec.add_dependency "railties", "~> 8.1"
end
