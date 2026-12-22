require "./spec_helper"

describe Marten::HTTP::Response::Live do
  describe "::new" do
    it "allows to initialize a live response from a content type and status code" do
      response = Marten::HTTP::Response::Live.new(content_type: "text/plain", status: 204) { }

      response.content_type.should eq "text/plain"
      response.status.should eq 204
    end

    it "sets the response content type to text/html if it is not specified" do
      response = Marten::HTTP::Response::Live.new { }

      response.content_type.should eq "text/html"
    end

    it "sets the status code to 200 if it is not specified" do
      response = Marten::HTTP::Response::Live.new { }

      response.status.should eq 200
    end
  end

  describe "#content" do
    it "raises NotImplementedError" do
      response = Marten::HTTP::Response::Live.new { }

      expect_raises(NotImplementedError) { response.content }
    end
  end

  describe "#content=" do
    it "raises NotImplementedError" do
      response = Marten::HTTP::Response::Live.new { }

      expect_raises(NotImplementedError) { response.content = "xyz" }
    end
  end

  describe "#write_to" do
    it "executes the configured callback against the provided IO" do
      response = Marten::HTTP::Response::Live.new do |io|
        io.print("foo")
        io.print("bar")
      end

      io = IO::Memory.new
      response.write_to(io)

      io.to_s.should eq "foobar"
    end
  end
end
