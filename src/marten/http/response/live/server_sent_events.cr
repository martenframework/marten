require "../../sse"

module Marten
  module HTTP
    class Response
      class Live < Response
        # Represents a live HTTP response configured for Server-Sent Events.
        #
        # This response type always uses the `text/event-stream` content type and sets the headers required for SSE
        # (`Cache-Control`, `Connection`, and `X-Accel-Buffering`). It writes events through an `HTTP::SSE::Stream`
        # while the handler is running.
        #
        # For iterator-based SSE responses, use `Streaming::ServerSentEvents`.
        class ServerSentEvents < Live
          def initialize(
            status : Int32 = 200,
            name : String? = nil,
            retry : Int32? = nil,
            &block : SSE::Stream ->
          )
            SSE.validate_field!("name", name)
            SSE.validate_retry!(retry)

            super(content_type: SSE::CONTENT_TYPE, status: status) do |io|
              stream = SSE::Stream.new(io, default_name: name, default_retry: retry)
              block.call(stream)
            end

            SSE.apply_headers(self)
          end
        end
      end
    end
  end
end
