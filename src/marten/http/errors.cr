module Marten
  module HTTP
    module Errors
      # Represents an error raised when a field contains an invalid value.
      class InvalidField < Exception; end

      # Represents an error raised when a not found response (404) should be returned by the server.
      #
      # This error can be raised in order to indicate to the Marten server that a not found response (404) should be
      # returned to the client.
      class NotFound < Exception; end

      # Represents an error raised a permission denied response (403) should be returned by the server.
      #
      # This error can be raised in order to indicate to the Marten server that a permission denied response (403)
      # should be returned to the client.
      class PermissionDenied < Exception; end

      # Represents an error raised when a suspicious operation is identified.
      #
      # This exception is raised when a user has performed an operation that should be considered suspicious because it
      # can have security implications. Such exception results in a bad request response sent to the client.
      class SuspiciousOperation < Exception; end

      # Represents an error raised when request parameters cannot be parsed.
      #
      # This exception is raised when the request body cannot be parsed according to its advertised content type (for
      # example a malformed `multipart/form-data` payload or an invalid `application/json` body). Such exception results
      # in a bad request response sent to the client.
      class InvalidRequestParameters < SuspiciousOperation; end

      # Represents an error raised when a request body is too large.
      #
      # This exception is raised when the size of a request body exceeds the configured maximum. This is to prevent
      # large requests that could be used in the context of DOS attacks.
      class RequestBodyTooBig < SuspiciousOperation; end

      # Represents an error raised when too many parameters are received for a given request.
      #
      # This exception is raised when too many parameters (such as GET or POST parameters) are received for a specific
      # request. This is to to prevent large requests that could be used in the context of DOS attacks.
      class TooManyParametersReceived < SuspiciousOperation; end

      # Represents an error raised when the host specified in the request doesn't match the list of allowed hosts.
      #
      # Marten has to be explicitly configured to serve a list of allowed hosts. This is to mitigate HTTP Host header
      # attacks.
      class UnexpectedHost < SuspiciousOperation; end

      # Represents an error raised when an unauthorized response (401) should be returned by the server.
      #
      # This error can be raised in order to indicate to the Marten server that an unauthorized response (401) should be
      # returned to the client.
      class Unauthorized < Exception; end

      # Represents an error raised when a condition is not met on a particular request, eg. because a middleware was not
      # applied as expected.
      class UnmetRequestCondition < Exception; end
    end
  end
end
