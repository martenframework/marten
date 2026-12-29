require "./concerns/can_bind_error"
require "./concerns/can_respond_with_json_errors"

module Marten
  module Handlers
    module Defaults
      class BadRequest < Template
        include CanBindError
        include CanRespondWithJsonErrors

        template_name DEFAULT_TEMPLATE_NAME

        def dispatch
          return json_error_response(error_message(DEFAULT_ERROR_MESSAGE), status: 400) if json_error_requested?

          render_to_response(status: 400)
        rescue ex : Marten::Template::Errors::TemplateNotFound
          raise ex if self.class.template_name != DEFAULT_TEMPLATE_NAME
          HTTP::Response::BadRequest.new(content: error_message(DEFAULT_ERROR_MESSAGE), content_type: "text/plain")
        end

        private DEFAULT_ERROR_MESSAGE = "Bad Request"
        private DEFAULT_TEMPLATE_NAME = "400.html"
      end
    end
  end
end
