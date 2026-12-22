require "./spec_helper"

describe Marten::HTTP::Response::Streaming::ServerSentEvents do
  describe "::new" do
    it "configures a streaming SSE response" do
      response = Marten::HTTP::Response::Streaming::ServerSentEvents.new(
        ["data: one\n\n", "data: two\n\n"].each,
        status: 201,
      )

      response.should be_a Marten::HTTP::Response::Streaming
      response.content_type.should eq "text/event-stream"
      response.status.should eq 201
      response.headers["Cache-Control"].should eq "no-cache"
      response.headers["Connection"].should eq "keep-alive"
      response.headers["X-Accel-Buffering"].should eq "no"
      response.streamed_content.to_a.should eq ["data: one\n\n", "data: two\n\n"]
    end
  end
end
