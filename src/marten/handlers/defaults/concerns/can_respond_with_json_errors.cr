module Marten
  module Handlers
    module Defaults
      # Provides JSON error responses for default error handlers.
      #
      # A JSON response is returned when the incoming request explicitly accepts `application/json` and does not
      # explicitly accept `text/html`. Wildcard media types such as `*/*` are ignored so that browsers and clients that
      # do not request JSON keep receiving the existing HTML or plain-text error responses.
      module CanRespondWithJsonErrors
        # Returns `true` if the current request should receive a JSON error response.
        def json_error_requested? : Bool
          request.accepts_explicitly?("application/json") && !request.accepts_explicitly?("text/html")
        end

        # Returns a JSON error response for the given message and status.
        def json_error_response(message : String, status : ::HTTP::Status | Int32)
          json({error: message}, status: status)
        end
      end
    end
  end
end
