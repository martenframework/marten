require "./concerns/can_bind_error"
require "./concerns/can_respond_with_json_errors"

module Marten
  module Handlers
    module Defaults
      class PageNotFound < Template
        include CanBindError
        include CanRespondWithJsonErrors

        template_name DEFAULT_TEMPLATE_NAME

        def dispatch
          return json_error_response(error_message(DEFAULT_ERROR_MESSAGE), status: 404) if json_error_requested?

          render_to_response(status: 404)
        rescue ex : Marten::Template::Errors::TemplateNotFound
          raise ex if self.class.template_name != DEFAULT_TEMPLATE_NAME
          HTTP::Response::NotFound.new(content: error_message(DEFAULT_ERROR_MESSAGE), content_type: "text/plain")
        end

        private DEFAULT_ERROR_MESSAGE = "The requested resource was not found."
        private DEFAULT_TEMPLATE_NAME = "404.html"
      end
    end
  end
end
