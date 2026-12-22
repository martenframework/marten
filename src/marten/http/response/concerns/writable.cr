module Marten
  module HTTP
    class Response
      # Interface for responses that write their body incrementally to an IO.
      #
      # Both `Streaming` (iterator of chunks) and `Live` (callback-driven writes) include this module. The server
      # response converter calls `#write_to` for any writable response.
      module Writable
        # Writes the response body to the provided IO.
        abstract def write_to(io : IO) : Nil
      end
    end
  end
end
