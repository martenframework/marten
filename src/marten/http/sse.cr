require "./sse/**"

module Marten
  module HTTP
    module SSE
      # Content type used by Server-Sent Events responses.
      CONTENT_TYPE = "text/event-stream"

      # Applies the standard Server-Sent Events response headers.
      def self.apply_headers(response : HTTP::Response) : Nil
        response["Cache-Control"] = "no-cache"
        response["Connection"] = "keep-alive"
        response["X-Accel-Buffering"] = "no"
      end

      # Raises if `value` contains characters that would break the SSE wire format.
      def self.validate_field!(field_name : String, value : String?) : Nil
        return if value.nil?
        return unless value.includes?('\0') || value.includes?('\n') || value.includes?('\r')

        raise Errors::InvalidField.new(
          "SSE #{field_name} must not contain NULL, LF, or CR characters"
        )
      end

      # Raises if `value` is a negative reconnection time.
      def self.validate_retry!(value : Int32?) : Nil
        return if value.nil? || value >= 0

        raise Errors::InvalidField.new("SSE retry must be greater than or equal to 0")
      end
    end
  end
end
