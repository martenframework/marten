require "./spec_helper"

describe Marten::HTTP::Response::Unauthorized do
  describe "::new" do
    it "allows to initialize a 401 HTTP response" do
      response = Marten::HTTP::Response::Unauthorized.new
      response.status.should eq 401
    end

    it "allows to initialize other response parameters" do
      response = Marten::HTTP::Response::Unauthorized.new(content: "Test content", content_type: "text/plain")
      response.status.should eq 401
      response.content.should eq "Test content"
      response.content_type.should eq "text/plain"
    end
  end
end
