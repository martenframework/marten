module Marten
  module Handlers
    module Defaults
      # Allows default error handlers to bind an associated error.
      module CanBindError
        @error : Exception? = nil

        # Returns the error associated with the handler, if any.
        getter error

        # Allows to associate an error with the handler.
        setter error

        # Associates an error with the handler.
        def bind_error(error : Exception) : Nil
          @error = error
        end

        # Returns the associated error message if it is present, otherwise the given default message.
        def error_message(default_message : String) : String
          message = error.try(&.message)
          message.nil? || message.empty? ? default_message : message
        end
      end
    end
  end
end
