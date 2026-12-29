require "./spec_helper"

describe Marten::Handlers::Defaults::CanBindError do
  describe "#bind_error" do
    it "associates an error with the handler" do
      handler = Marten::Handlers::Defaults::CanBindErrorSpec::Test.new
      error = Exception.new("CSRF token is missing")

      handler.bind_error(error)

      handler.error.should eq error
    end
  end

  describe "#error_message" do
    it "returns the default message if no error is associated" do
      handler = Marten::Handlers::Defaults::CanBindErrorSpec::Test.new

      handler.error_message("403 Forbidden").should eq "403 Forbidden"
    end

    it "returns the default message if the associated error has no message" do
      handler = Marten::Handlers::Defaults::CanBindErrorSpec::Test.new
      handler.bind_error(Exception.new)

      handler.error_message("403 Forbidden").should eq "403 Forbidden"
    end

    it "returns the associated error message if it is present" do
      handler = Marten::Handlers::Defaults::CanBindErrorSpec::Test.new
      handler.bind_error(Exception.new("CSRF token is missing"))

      handler.error_message("403 Forbidden").should eq "CSRF token is missing"
    end
  end
end

class Marten::Handlers::Defaults::CanBindErrorSpec::Test
  include Marten::Handlers::Defaults::CanBindError
end
