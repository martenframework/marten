module Marten
  module HTTP
    module SSE
      # Helper object allowing to write encoded SSE events and keepalive pings to an IO stream.
      #
      # Default `name` and `retry` values configured when initializing the stream are applied to every written event
      # unless they are explicitly overridden. Passing `nil` for those keyword arguments keeps the stream default; it
      # does not clear it.
      class Stream
        def initialize(
          @io : IO,
          @default_name : String? = nil,
          @default_retry : Int32? = nil,
        )
          SSE.validate_field!("name", @default_name)
          SSE.validate_retry!(@default_retry)
        end

        # Writes a data event to the stream.
        #
        # When `data` is not a `String`, it is serialized as JSON before being written.
        def write(
          data : String,
          *,
          id : String? = nil,
          name : String? = nil,
          retry : Int32? = nil,
        ) : Nil
          write_event(
            Event.new(
              data: data,
              id: id,
              name: name.nil? ? @default_name : name,
              retry: retry.nil? ? @default_retry : retry,
            )
          )
        end

        # :ditto:
        def write(
          data,
          *,
          id : String? = nil,
          name : String? = nil,
          retry : Int32? = nil,
        ) : Nil
          write(data.to_json, id: id, name: name, retry: retry)
        end

        # Writes a fully constructed `Event` to the stream.
        #
        # Default `name` and `retry` values are applied when the event does not define them.
        def write_event(event : Event) : Nil
          resolved = Event.new(
            data: event.data,
            id: event.id,
            name: event.name.nil? ? @default_name : event.name,
            retry: event.retry.nil? ? @default_retry : event.retry,
          )

          @io.print(Encoder.encode(resolved))
          @io.flush
        end

        # Writes an SSE comment used as a keepalive ping.
        #
        # The comment must not contain NULL, LF, or CR characters.
        def ping(comment : String = "") : Nil
          @io.print(Encoder.encode_comment(comment))
          @io.flush
        end
      end
    end
  end
end
