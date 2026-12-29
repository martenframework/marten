require "./concerns/can_bind_error"
require "./concerns/can_respond_with_json_errors"

module Marten
  module Handlers
    module Defaults
      class ServerError < Template
        include CanBindError
        include CanRespondWithJsonErrors

        template_name DEFAULT_TEMPLATE_NAME

        def dispatch
          return json_error_response(error_message(DEFAULT_ERROR_MESSAGE), status: 500) if json_error_requested?

          render_to_response(status: 500)
        rescue ex : Marten::Template::Errors::TemplateNotFound
          raise ex if self.class.template_name != DEFAULT_TEMPLATE_NAME
          HTTP::Response::InternalServerError.new(
            content: error_message(DEFAULT_ERROR_MESSAGE),
            content_type: "text/plain"
          )
        end

        private DEFAULT_ERROR_MESSAGE = "Internal Server Error"
        private DEFAULT_TEMPLATE_NAME = "500.html"
      end
    end
  end
end
