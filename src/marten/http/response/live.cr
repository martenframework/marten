require "./concerns/writable"
require "./live/**"

module Marten
  module HTTP
    class Response
      # Represents a live HTTP response that writes directly to the response IO while the request is processed.
      #
      # Unlike a regular response (whose content is fully buffered before being sent) or a streaming response (whose
      # content comes from a pre-built iterator of strings), a live response executes a callback with the underlying
      # response IO. This allows handlers to push data to the client incrementally while still running.
      class Live < Response
        include Writable

        @write_proc : Proc(IO, Nil)

        def initialize(
          @content_type : String = DEFAULT_CONTENT_TYPE,
          @status : Int32 = 200,
          &block : IO ->
        )
          super(content: "", content_type: @content_type, status: @status)
          @write_proc = block
        end

        def content
          raise NotImplementedError.new(
            "This response has no content, please write to the response IO via #write_to instead."
          )
        end

        def content=(val)
          raise NotImplementedError.new(
            "This response has no content, please write to the response IO via #write_to instead."
          )
        end

        # Executes the live write callback against the provided IO.
        def write_to(io : IO) : Nil
          @write_proc.call(io)
        end
      end
    end
  end
end
