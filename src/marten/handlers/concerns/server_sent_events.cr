module Marten
  module Handlers
    # Provides helpers for returning Server-Sent Events responses from handlers.
    module ServerSentEvents
      # Returns an SSE response that writes events while the handler is running.
      #
      # The block receives an `HTTP::SSE::Stream` that can be used to write events and keepalive pings. Optional
      # `name` and `retry` values are applied as defaults for every event written through the stream unless
      # overridden per event. Passing `nil` for `name` or `retry` on `#write` keeps the stream default; there is no way
      # to clear a configured default on a per-event basis.
      #
      # When the current request is a `HEAD` request, the block is not executed and an empty SSE response with the
      # standard SSE headers is returned instead.
      def sse(
        *,
        name : String? = nil,
        retry : Int32? = nil,
        status : ::HTTP::Status | Int32 = 200,
        &block : HTTP::SSE::Stream ->
      )
        HTTP::SSE.validate_field!("name", name)
        HTTP::SSE.validate_retry!(retry)

        return sse_head_response(status) if request.head?

        HTTP::Response::Live::ServerSentEvents.new(
          status: ::HTTP::Status.new(status).to_i,
          name: name,
          retry: retry,
          &block
        )
      end

      # Returns an SSE response generated from an iterator of events.
      #
      # Each item yielded by the iterator can be an `HTTP::SSE::Event`, a `String` (used as the event data), or any
      # other object, which is serialized as JSON before being written. This variant reuses the streaming response
      # infrastructure and returns an `HTTP::Response::Streaming::ServerSentEvents` response.
      #
      # When the current request is a `HEAD` request, the iterator is not consumed and an empty SSE response with the
      # standard SSE headers is returned instead.
      def sse(
        *,
        events : Iterator(T),
        name : String? = nil,
        retry : Int32? = nil,
        status : ::HTTP::Status | Int32 = 200,
      ) forall T
        HTTP::SSE.validate_field!("name", name)
        HTTP::SSE.validate_retry!(retry)

        return sse_head_response(status) if request.head?

        streamed_content = events.map do |event|
          resolved = case event
                     when HTTP::SSE::Event
                       HTTP::SSE::Event.new(
                         data: event.data,
                         id: event.id,
                         name: event.name.nil? ? name : event.name,
                         retry: event.retry.nil? ? retry : event.retry,
                       )
                     when String
                       HTTP::SSE::Event.new(data: event, name: name, retry: retry)
                     else
                       HTTP::SSE::Event.new(data: event.to_json, name: name, retry: retry)
                     end

          HTTP::SSE::Encoder.encode(resolved)
        end

        HTTP::Response::Streaming::ServerSentEvents.new(
          streamed_content,
          status: ::HTTP::Status.new(status).to_i,
        )
      end

      # Returns the value of the `Last-Event-ID` request header, if present.
      #
      # Clients automatically send this header when reconnecting to an SSE endpoint, allowing handlers to resume
      # streams from the last successfully received event.
      def last_sse_event_id : String?
        request.headers["Last-Event-ID"]?
      end

      private def sse_head_response(status : ::HTTP::Status | Int32) : HTTP::Response
        response = HTTP::Response.new(
          content: "",
          content_type: HTTP::SSE::CONTENT_TYPE,
          status: ::HTTP::Status.new(status).to_i,
        )
        HTTP::SSE.apply_headers(response)
        response
      end
    end
  end
end
