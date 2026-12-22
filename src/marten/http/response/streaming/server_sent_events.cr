require "../../sse"

module Marten
  module HTTP
    class Response
      class Streaming < Response
        # Represents an iterator-based HTTP response configured for Server-Sent Events.
        #
        # This response reuses `HTTP::Response::Streaming` while applying the standard SSE content type and headers.
        # `streamed_content` must already contain encoded SSE messages. Prefer the handler `#sse` helper, which encodes
        # events automatically, or `Live::ServerSentEvents` when events need to be written while the handler is running.
        class ServerSentEvents < Streaming
          def initialize(
            streamed_content : Iterator(String),
            status : Int32 = 200,
          )
            super(
              streamed_content: streamed_content,
              content_type: SSE::CONTENT_TYPE,
              status: status,
            )

            SSE.apply_headers(self)
          end
        end
      end
    end
  end
end
