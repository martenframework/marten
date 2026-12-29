require "../concerns/can_bind_error"
require "../concerns/can_respond_with_json_errors"

module Marten
  module Handlers
    module Defaults
      module Debug
        # Handles page not found errors in debug mode.
        #
        # A "welcome" page is returned by this Handler if the requested path corresponds to the root of the application.
        # Otherwise, a standard "Page not found" response is returned.
        class PageNotFound < Handler
          include Defaults::CanBindError
          include Defaults::CanRespondWithJsonErrors

          @auth_available = false

          def dispatch
            if request.path == "/"
              render_welcome_page
            elsif json_error_requested?
              json_error_response(error_message("The requested resource was not found."), status: 404)
            else
              render_not_found_page
            end
          end

          private getter? auth_available

          private def render_not_found_page
            HTTP::Response::NotFound.new(ECR.render("#{__DIR__}/templates/page_not_found.html.ecr"))
          end

          private def render_welcome_page
            begin
              Marten.routes.reverse("auth:sign_up")
              @auth_available = true
            rescue Routing::Errors::NoReverseMatch
            end

            HTTP::Response::NotFound.new(ECR.render("#{__DIR__}/templates/welcome.html.ecr"))
          end
        end
      end
    end
  end
end
