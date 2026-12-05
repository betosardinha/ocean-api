# frozen_string_literal: true

RSpec.describe Ocean::Api::ErrorHandling do
  subject(:response) do
    Rack::MockRequest.new(ErrorHandlingController.action(action)).post("/", input: body, **env)
  end

  let(:body) { "{}" }
  let(:env) { { "CONTENT_TYPE" => "application/json", "action_dispatch.logger" => Logger.new(nil) } }
  let(:json) { JSON.parse(response.body, symbolize_names: true) }

  context "when params fail validation" do
    let(:action) { :validation_error }

    it { expect(response.status).to eq(422) }

    it "renders the validation errors" do
      expect(json).to include(
        code: "validation_failed",
        message: "Validation failed",
        errors: [ { attribute: "name", code: "blank", message: "Name can't be blank" } ]
      )
    end
  end

  context "when a record fails validation" do
    let(:action) { :record_invalid }

    it { expect(response.status).to eq(422) }

    it "renders the record errors" do
      expect(json).to include(errors: [ { attribute: "id", code: "blank", message: "Id can't be blank" } ])
    end
  end

  context "when a record is not found" do
    let(:action) { :not_found }

    it { expect(response.status).to eq(404) }
    it { expect(json).to include(code: "not_found", message: "Resource not found") }
  end

  context "when a record is not unique" do
    let(:action) { :not_unique }

    it { expect(response.status).to eq(409) }
    it { expect(json).to include(code: "conflict", message: "Resource already exists") }
  end

  context "when a required parameter is missing" do
    let(:action) { :parameter_missing }

    it { expect(response.status).to eq(400) }
    it { expect(json).to include(code: "parameter_missing", message: "Missing parameter: user") }
  end

  context "when the body is not valid JSON" do
    let(:action) { :parse_error }
    let(:body) { "{invalid" }

    it { expect(response.status).to eq(400) }
    it { expect(json).to include(code: "invalid_json", message: "Request body is not valid JSON") }
  end
end
