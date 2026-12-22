require "./spec_helper"

describe Marten::Handlers::ServerSentEvents do
  describe "#sse" do
    it "returns a live SSE response when a block is provided" do
      request = Marten::HTTP::Request.new(
        ::HTTP::Request.new(
          method: "GET",
          resource: "/test",
          headers: HTTP::Headers{"Host" => "example.com"}
        )
      )

      handler = Marten::Handlers::ServerSentEventsSpec::TestHandler.new(request)
      response = handler.sse(name: "notification", retry: 3000) do |stream|
        stream.write("hello", id: "1")
      end

      response.should be_a Marten::HTTP::Response::Live::ServerSentEvents
      response = response.as(Marten::HTTP::Response::Live::ServerSentEvents)
      response.content_type.should eq "text/event-stream"
      response.headers["Cache-Control"].should eq "no-cache"
      response.headers["Connection"].should eq "keep-alive"
      response.headers["X-Accel-Buffering"].should eq "no"

      io = IO::Memory.new
      response.write_to(io)
      io.to_s.should eq "id: 1\nevent: notification\nretry: 3000\ndata: hello\n\n"
    end

    it "returns a streaming SSE response from an iterator of events" do
      request = Marten::HTTP::Request.new(
        ::HTTP::Request.new(
          method: "GET",
          resource: "/test",
          headers: HTTP::Headers{"Host" => "example.com"}
        )
      )

      events = [
        Marten::HTTP::SSE::Event.new(data: "one", id: "1"),
        Marten::HTTP::SSE::Event.new(data: "two"),
      ].each

      handler = Marten::Handlers::ServerSentEventsSpec::TestHandler.new(request)
      response = handler.sse(events: events, name: "update", retry: 1000)

      response.should be_a Marten::HTTP::Response::Streaming::ServerSentEvents
      response.should be_a Marten::HTTP::Response::Streaming
      response = response.as(Marten::HTTP::Response::Streaming::ServerSentEvents)
      response.content_type.should eq "text/event-stream"
      response.headers["Cache-Control"].should eq "no-cache"
      response.headers["Connection"].should eq "keep-alive"
      response.headers["X-Accel-Buffering"].should eq "no"
      response.streamed_content.to_a.should eq [
        "id: 1\nevent: update\nretry: 1000\ndata: one\n\n",
        "event: update\nretry: 1000\ndata: two\n\n",
      ]
    end

    it "returns a streaming SSE response from an iterator of strings" do
      request = Marten::HTTP::Request.new(
        ::HTTP::Request.new(
          method: "GET",
          resource: "/test",
          headers: HTTP::Headers{"Host" => "example.com"}
        )
      )

      handler = Marten::Handlers::ServerSentEventsSpec::TestHandler.new(request)
      response = handler.sse(events: ["a", "b"].each)

      response.should be_a Marten::HTTP::Response::Streaming::ServerSentEvents
      response.as(Marten::HTTP::Response::Streaming::ServerSentEvents).streamed_content.to_a.should eq [
        "data: a\n\n",
        "data: b\n\n",
      ]
    end

    it "returns a streaming SSE response from an iterator of serializable objects" do
      request = Marten::HTTP::Request.new(
        ::HTTP::Request.new(
          method: "GET",
          resource: "/test",
          headers: HTTP::Headers{"Host" => "example.com"}
        )
      )

      handler = Marten::Handlers::ServerSentEventsSpec::TestHandler.new(request)
      response = handler.sse(events: [{message: "one"}, {message: "two"}].each)

      response.should be_a Marten::HTTP::Response::Streaming::ServerSentEvents
      response.as(Marten::HTTP::Response::Streaming::ServerSentEvents).streamed_content.to_a.should eq [
        "data: {\"message\":\"one\"}\n\n",
        "data: {\"message\":\"two\"}\n\n",
      ]
    end

    it "returns an empty SSE response for HEAD requests without executing the live block" do
      request = Marten::HTTP::Request.new(
        ::HTTP::Request.new(
          method: "HEAD",
          resource: "/test",
          headers: HTTP::Headers{"Host" => "example.com"}
        )
      )

      handler = Marten::Handlers::ServerSentEventsSpec::TestHandler.new(request)
      block_executed = false
      response = handler.sse(status: 200) do |stream|
        block_executed = true
        stream.write("hello")
      end

      block_executed.should be_false
      response.should_not be_a Marten::HTTP::Response::Live
      response.content.should eq ""
      response.content_type.should eq "text/event-stream"
      response.status.should eq 200
      response.headers["Cache-Control"].should eq "no-cache"
      response.headers["Connection"].should eq "keep-alive"
      response.headers["X-Accel-Buffering"].should eq "no"
    end

    it "returns an empty SSE response for HEAD requests without consuming the events iterator" do
      request = Marten::HTTP::Request.new(
        ::HTTP::Request.new(
          method: "HEAD",
          resource: "/test",
          headers: HTTP::Headers{"Host" => "example.com"}
        )
      )

      events = ["one", "two"].each
      handler = Marten::Handlers::ServerSentEventsSpec::TestHandler.new(request)
      response = handler.sse(events: events)

      events.next.should eq "one"
      response.should_not be_a Marten::HTTP::Response::Streaming
      response.content.should eq ""
      response.content_type.should eq "text/event-stream"
      response.headers["Cache-Control"].should eq "no-cache"
    end
  end

  describe "#last_sse_event_id" do
    it "returns the Last-Event-ID request header value" do
      request = Marten::HTTP::Request.new(
        ::HTTP::Request.new(
          method: "GET",
          resource: "/test",
          headers: HTTP::Headers{"Host" => "example.com", "Last-Event-ID" => "42"}
        )
      )

      handler = Marten::Handlers::ServerSentEventsSpec::TestHandler.new(request)

      handler.last_sse_event_id.should eq "42"
    end

    it "returns nil when the Last-Event-ID header is not present" do
      request = Marten::HTTP::Request.new(
        ::HTTP::Request.new(
          method: "GET",
          resource: "/test",
          headers: HTTP::Headers{"Host" => "example.com"}
        )
      )

      handler = Marten::Handlers::ServerSentEventsSpec::TestHandler.new(request)

      handler.last_sse_event_id.should be_nil
    end
  end
end

module Marten::Handlers::ServerSentEventsSpec
  class TestHandler
    include Marten::Handlers::ServerSentEvents

    getter request

    def initialize(@request : Marten::HTTP::Request)
    end
  end
end
