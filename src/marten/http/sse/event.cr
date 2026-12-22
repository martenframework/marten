module Marten
  module HTTP
    module SSE
      # Represents a single Server-Sent Event.
      #
      # An event is composed of a mandatory `data` payload and optional `id`, `name` (mapped to the SSE `event` field),
      # and `retry` fields.
      #
      # `id` and `name` must not contain NULL, LF, or CR characters. Passing untrusted values into these fields without
      # validation can break the SSE wire format. `retry` must be greater than or equal to 0 when provided.
      struct Event
        # Returns the event data payload.
        getter data

        # Returns the optional event identifier.
        getter id

        # Returns the optional event type name (SSE `event` field).
        getter name

        # Returns the optional reconnection time in milliseconds.
        getter retry

        def initialize(
          @data : String,
          @id : String? = nil,
          @name : String? = nil,
          @retry : Int32? = nil,
        )
          SSE.validate_field!("id", @id)
          SSE.validate_field!("name", @name)
          SSE.validate_retry!(@retry)
        end
      end
    end
  end
end
