module Marten
  module Server
    module Handlers
      # Converts Marten HTTP responses to HTTP responses.
      module HandlerResponseConverter
        def convert_handler_response(context : ::HTTP::Server::Context, response : HTTP::Response)
          context.response.status_code = response.status
          context.response.headers.merge!(response.headers.to_stdlib) if !response.headers.empty?
          context.response.content_type = response.content_type.to_s

          if !context.marten.request.cookies.set_cookies.empty?
            context.marten.request.cookies.set_cookies.each { |cookie| context.response.cookies << cookie }
          end

          if !response.cookies.set_cookies.empty?
            response.cookies.set_cookies.each { |cookie| context.response.cookies << cookie }
          end

          if response.is_a?(HTTP::Response::Writable)
            response.write_to(context.response)
          else
            context.response.print(response.content)
          end
        end
      end
    end
  end
end
