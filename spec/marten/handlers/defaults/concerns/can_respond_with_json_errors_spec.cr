require "./spec_helper"

describe Marten::Handlers::Defaults::CanRespondWithJsonErrors do
  describe "#json_error_requested?" do
    it "returns true if the request explicitly accepts JSON" do
      request = Marten::HTTP::Request.new(
        ::HTTP::Request.new(
          method: "GET",
          resource: "/",
          headers: HTTP::Headers{"Host" => "example.com", "Accept" => "application/json"}
        )
      )

      handler = Marten::Handlers::Defaults::CanRespondWithJsonErrorsSpec::TestHandler.new(request)

      handler.json_error_requested?.should be_true
    end

    it "returns false if the Accept header only contains a wildcard media type" do
      request = Marten::HTTP::Request.new(
        ::HTTP::Request.new(
          method: "GET",
          resource: "/",
          headers: HTTP::Headers{"Host" => "example.com", "Accept" => "*/*"}
        )
      )

      handler = Marten::Handlers::Defaults::CanRespondWithJsonErrorsSpec::TestHandler.new(request)

      handler.json_error_requested?.should be_false
    end

    it "returns false if the request explicitly accepts both JSON and HTML" do
      request = Marten::HTTP::Request.new(
        ::HTTP::Request.new(
          method: "GET",
          resource: "/",
          headers: HTTP::Headers{"Host" => "example.com", "Accept" => "application/json, text/html"}
        )
      )

      handler = Marten::Handlers::Defaults::CanRespondWithJsonErrorsSpec::TestHandler.new(request)

      handler.json_error_requested?.should be_false
    end

    it "returns false if the request does not explicitly accept JSON" do
      request = Marten::HTTP::Request.new(
        ::HTTP::Request.new(
          method: "GET",
          resource: "/",
          headers: HTTP::Headers{"Host" => "example.com", "Accept" => "text/html"}
        )
      )

      handler = Marten::Handlers::Defaults::CanRespondWithJsonErrorsSpec::TestHandler.new(request)

      handler.json_error_requested?.should be_false
    end

    it "returns false if no Accept header is provided" do
      request = Marten::HTTP::Request.new(
        ::HTTP::Request.new(
          method: "GET",
          resource: "/",
          headers: HTTP::Headers{"Host" => "example.com"}
        )
      )

      handler = Marten::Handlers::Defaults::CanRespondWithJsonErrorsSpec::TestHandler.new(request)

      handler.json_error_requested?.should be_false
    end
  end

  describe "#json_error_response" do
    it "returns a JSON response with the given error message and status" do
      request = Marten::HTTP::Request.new(
        ::HTTP::Request.new(
          method: "GET",
          resource: "/",
          headers: HTTP::Headers{"Host" => "example.com"}
        )
      )

      handler = Marten::Handlers::Defaults::CanRespondWithJsonErrorsSpec::TestHandler.new(request)
      response = handler.json_error_response("The requested resource was not found.", status: 404)

      response.status.should eq 404
      response.content_type.should eq "application/json"
      JSON.parse(response.content)["error"].should eq "The requested resource was not found."
    end

    it "allows to specify the status as an HTTP::Status value" do
      request = Marten::HTTP::Request.new(
        ::HTTP::Request.new(
          method: "GET",
          resource: "/",
          headers: HTTP::Headers{"Host" => "example.com"}
        )
      )

      handler = Marten::Handlers::Defaults::CanRespondWithJsonErrorsSpec::TestHandler.new(request)
      response = handler.json_error_response("Bad Request", status: ::HTTP::Status::BAD_REQUEST)

      response.status.should eq 400
      response.content_type.should eq "application/json"
      JSON.parse(response.content)["error"].should eq "Bad Request"
    end
  end
end

module Marten::Handlers::Defaults::CanRespondWithJsonErrorsSpec
  class TestHandler < Marten::Handlers::Base
    include Marten::Handlers::Defaults::CanRespondWithJsonErrors
  end
end
