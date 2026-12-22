require "./spec_helper"

describe Marten::HTTP::Response::Live::ServerSentEvents do
  describe "::new" do
    it "configures the response for Server-Sent Events" do
      response = Marten::HTTP::Response::Live::ServerSentEvents.new { }

      response.content_type.should eq "text/event-stream"
      response.status.should eq 200
      response.headers["Cache-Control"].should eq "no-cache"
      response.headers["Connection"].should eq "keep-alive"
      response.headers["X-Accel-Buffering"].should eq "no"
    end

    it "allows to override the status code" do
      response = Marten::HTTP::Response::Live::ServerSentEvents.new(status: 201) { }

      response.status.should eq 201
    end

    it "raises when the default name contains a newline" do
      expect_raises(Marten::HTTP::Errors::InvalidField) do
        Marten::HTTP::Response::Live::ServerSentEvents.new(name: "bad\nname") { }
      end
    end

    it "raises when the default retry value is negative" do
      expect_raises(Marten::HTTP::Errors::InvalidField) do
        Marten::HTTP::Response::Live::ServerSentEvents.new(retry: -1) { }
      end
    end

    it "writes events through an SSE stream using the configured defaults" do
      response = Marten::HTTP::Response::Live::ServerSentEvents.new(name: "notification", retry: 3000) do |stream|
        stream.write("hello", id: "1")
        stream.ping
      end

      io = IO::Memory.new
      response.write_to(io)

      io.to_s.should eq "id: 1\nevent: notification\nretry: 3000\ndata: hello\n\n:\n\n"
    end
  end
end
