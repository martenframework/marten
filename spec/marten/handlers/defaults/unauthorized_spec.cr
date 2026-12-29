require "./spec_helper"

describe Marten::Handlers::Defaults::Unauthorized do
  describe "#dispatch" do
    it "returns a default text response if the 401.html template is not defined" do
      request = Marten::HTTP::Request.new(
        ::HTTP::Request.new(
          method: "GET",
          resource: "/",
          headers: HTTP::Headers{"Host" => "example.com"}
        )
      )

      handler = Marten::Handlers::Defaults::Unauthorized.new(request)

      response = handler.dispatch
      response.status.should eq 401
      response.content.should eq "401 Unauthorized"
      response.content_type.should eq "text/plain"
    end

    it "returns a JSON response if the request explicitly accepts JSON" do
      request = Marten::HTTP::Request.new(
        ::HTTP::Request.new(
          method: "GET",
          resource: "/",
          headers: HTTP::Headers{"Host" => "example.com", "Accept" => "application/json"}
        )
      )

      handler = Marten::Handlers::Defaults::Unauthorized.new(request)

      response = handler.dispatch
      response.status.should eq 401
      response.content_type.should eq "application/json"
      JSON.parse(response.content)["error"].should eq "401 Unauthorized"
    end

    it "uses the associated error message if it is present" do
      request = Marten::HTTP::Request.new(
        ::HTTP::Request.new(
          method: "GET",
          resource: "/",
          headers: HTTP::Headers{"Host" => "example.com"}
        )
      )

      handler = Marten::Handlers::Defaults::Unauthorized.new(request)
      handler.bind_error(Marten::HTTP::Errors::Unauthorized.new("Authentication required"))

      response = handler.dispatch
      response.status.should eq 401
      response.content.should eq "Authentication required"
      response.content_type.should eq "text/plain"
    end

    it "uses the associated error message in the JSON response if it is present" do
      request = Marten::HTTP::Request.new(
        ::HTTP::Request.new(
          method: "GET",
          resource: "/",
          headers: HTTP::Headers{"Host" => "example.com", "Accept" => "application/json"}
        )
      )

      handler = Marten::Handlers::Defaults::Unauthorized.new(request)
      handler.bind_error(Marten::HTTP::Errors::Unauthorized.new("Authentication required"))

      response = handler.dispatch
      response.status.should eq 401
      response.content_type.should eq "application/json"
      JSON.parse(response.content)["error"].should eq "Authentication required"
    end

    context "with templates" do
      around_each do |t|
        original_template_loaders = Marten.templates.loaders

        Marten.templates.loaders = [] of Marten::Template::Loader::Base
        Marten.templates.loaders << Marten::Template::Loader::FileSystem.new(
          "#{__DIR__}/unauthorized_spec/templates"
        )

        t.run

        Marten.templates.loaders = original_template_loaders
      end

      it "returns the rendered content of the 401.html template if it exists" do
        request = Marten::HTTP::Request.new(
          ::HTTP::Request.new(
            method: "GET",
            resource: "/",
            headers: HTTP::Headers{"Host" => "example.com"}
          )
        )

        handler = Marten::Handlers::Defaults::Unauthorized.new(request)

        response = handler.dispatch
        response.status.should eq 401
        response.content.strip.should eq "UNAUTHORIZED"
        response.content_type.should eq "text/html"
      end

      it "returns the rendered content of a custom template if it exists" do
        request = Marten::HTTP::Request.new(
          ::HTTP::Request.new(
            method: "GET",
            resource: "/",
            headers: HTTP::Headers{"Host" => "example.com"}
          )
        )

        handler = Marten::Handlers::Defaults::UnauthorizedSpec::TestHandler.new(request)

        response = handler.dispatch
        response.status.should eq 401
        response.content.strip.should eq "CUSTOM UNAUTHORIZED"
        response.content_type.should eq "text/html"
      end

      it "raises TemplateNotFound if a custom template does not exist" do
        request = Marten::HTTP::Request.new(
          ::HTTP::Request.new(
            method: "GET",
            resource: "/",
            headers: HTTP::Headers{"Host" => "example.com"}
          )
        )

        handler = Marten::Handlers::Defaults::UnauthorizedSpec::InvalidTestHandler.new(request)

        expect_raises(Marten::Template::Errors::TemplateNotFound) do
          handler.dispatch
        end
      end
    end
  end
end

module Marten::Handlers::Defaults::UnauthorizedSpec
  class TestHandler < Marten::Handlers::Defaults::Unauthorized
    template_name "custom_401.html"
  end

  class InvalidTestHandler < Marten::Handlers::Defaults::Unauthorized
    template_name "invalid_401.html"
  end
end
