require "./spec_helper"

describe Marten::Server::Handlers::Error do
  describe "#call" do
    it "completes as expected in case of no errors" do
      output_io = IO::Memory.new
      handler = Marten::Server::Handlers::Error.new
      handler.next = HTTP::Handler::HandlerProc.new do |ctx|
        ctx.response.output = output_io
        ctx.response.print("It works")
      end

      ctx = HTTP::Server::Context.new(
        request: ::HTTP::Request.new(
          method: "GET",
          resource: "/",
          headers: HTTP::Headers{"Host" => "example.com", "Accept-Language" => "FR,en;q=0.5"}
        ),
        response: ::HTTP::Server::Response.new(io: IO::Memory.new)
      )

      handler.call(ctx)

      output_io.rewind.gets.should eq "It works"
    end

    it "calls the page not found handler in case of a Marten::HTTP::Errors::NotFound error" do
      output_io = IO::Memory.new
      handler = Marten::Server::Handlers::Error.new
      handler.next = HTTP::Handler::HandlerProc.new do |ctx|
        ctx.response.output = output_io
        raise Marten::HTTP::Errors::NotFound.new("This is bad")
      end

      ctx = HTTP::Server::Context.new(
        request: ::HTTP::Request.new(
          method: "GET",
          resource: "/",
          headers: HTTP::Headers{"Host" => "example.com", "Accept-Language" => "FR,en;q=0.5"}
        ),
        response: ::HTTP::Server::Response.new(io: IO::Memory.new)
      )

      handler.call(ctx)

      output_io.rewind.gets.not_nil!.includes?("This is bad")
    end

    it "calls the page not found handler in case of a Marten::Routing::Errors::NoResolveMatch error" do
      output_io = IO::Memory.new
      handler = Marten::Server::Handlers::Error.new
      handler.next = HTTP::Handler::HandlerProc.new do |ctx|
        ctx.response.output = output_io
        raise Marten::Routing::Errors::NoResolveMatch.new("This is bad")
      end

      ctx = HTTP::Server::Context.new(
        request: ::HTTP::Request.new(
          method: "GET",
          resource: "/",
          headers: HTTP::Headers{"Host" => "example.com", "Accept-Language" => "FR,en;q=0.5"}
        ),
        response: ::HTTP::Server::Response.new(io: IO::Memory.new)
      )

      handler.call(ctx)

      output_io.rewind.gets.not_nil!.includes?("The requested resource was not found")
    end

    it "calls the bad request handler in case of a Marten::HTTP::Errors::SuspiciousOperation error" do
      output_io = IO::Memory.new
      handler = Marten::Server::Handlers::Error.new
      handler.next = HTTP::Handler::HandlerProc.new do |ctx|
        ctx.response.output = output_io
        raise Marten::HTTP::Errors::SuspiciousOperation.new("This is bad")
      end

      ctx = HTTP::Server::Context.new(
        request: ::HTTP::Request.new(
          method: "GET",
          resource: "/",
          headers: HTTP::Headers{"Host" => "example.com", "Accept-Language" => "FR,en;q=0.5"}
        ),
        response: ::HTTP::Server::Response.new(io: IO::Memory.new)
      )

      handler.call(ctx)

      output_io.rewind.gets.not_nil!.includes?("This is bad")
    end

    it "calls the debug server error handler in case of a Marten::HTTP::Errors::SuspiciousOperation error in debug" do
      with_overridden_setting("debug", true) do
        output_io = IO::Memory.new
        handler = Marten::Server::Handlers::Error.new
        handler.next = HTTP::Handler::HandlerProc.new do |ctx|
          ctx.response.output = output_io
          raise Marten::HTTP::Errors::SuspiciousOperation.new("This is bad")
        end

        ctx = HTTP::Server::Context.new(
          request: ::HTTP::Request.new(
            method: "GET",
            resource: "/",
            headers: HTTP::Headers{"Host" => "example.com", "Accept-Language" => "FR,en;q=0.5"}
          ),
          response: ::HTTP::Server::Response.new(io: IO::Memory.new)
        )

        handler.call(ctx)

        ctx.response.status_code.should eq 400

        output = output_io.rewind.gets.not_nil!
        output.includes?("Marten::HTTP::Errors::SuspiciousOperation at")
        output.includes?("Traceback")
        output.includes?("General information")
      end
    end

    it "calls the bad request handler when the request body is too large" do
      output_io = IO::Memory.new
      error_handler = Marten::Server::Handlers::Error.new
      middleware_handler = Marten::Server::Handlers::Middleware.new
      error_handler.next = middleware_handler
      middleware_handler.next = HTTP::Handler::HandlerProc.new do |ctx|
        ctx.marten.response = Marten::HTTP::Response.new("It works", status: 200)
      end

      ctx = HTTP::Server::Context.new(
        request: ::HTTP::Request.new(
          method: "POST",
          resource: "/",
          headers: HTTP::Headers{"Host" => "example.com"},
          body: "123456"
        ),
        response: ::HTTP::Server::Response.new(io: IO::Memory.new)
      )
      ctx.response.output = output_io

      with_overridden_setting("request_max_body_size", 5) do
        error_handler.call(ctx)
      end

      ctx.response.status_code.should eq 400
      ctx.response.headers["Connection"]?.should eq "close"
      output_io.rewind.gets.not_nil!.includes?("The request body is too large")
    end

    it "closes the connection when the request body is too large in debug mode" do
      with_overridden_setting("debug", true) do
        output_io = IO::Memory.new
        error_handler = Marten::Server::Handlers::Error.new
        middleware_handler = Marten::Server::Handlers::Middleware.new
        error_handler.next = middleware_handler
        middleware_handler.next = HTTP::Handler::HandlerProc.new do |ctx|
          ctx.marten.response = Marten::HTTP::Response.new("It works", status: 200)
        end

        ctx = HTTP::Server::Context.new(
          request: ::HTTP::Request.new(
            method: "POST",
            resource: "/",
            headers: HTTP::Headers{"Host" => "example.com"},
            body: "123456"
          ),
          response: ::HTTP::Server::Response.new(io: IO::Memory.new)
        )
        ctx.response.output = output_io

        with_overridden_setting("request_max_body_size", 5) do
          error_handler.call(ctx)
        end

        ctx.response.status_code.should eq 400
        ctx.response.headers["Connection"]?.should eq "close"
      end
    end

    it "does not parse unread oversized request body bytes as a subsequent request" do
      with_overridden_setting("allowed_hosts", ["example.com"]) do
        with_overridden_setting("request_max_body_size", 5) do
          smuggled_request = "GET /dummy HTTP/1.1\r\nHost: example.com\r\nConnection: close\r\n\r\n"
          response = Marten::Server::Handlers::ErrorSpec.process_requests(String.build do |io|
            io << "POST /dummy HTTP/1.1\r\n"
            io << "Host: example.com\r\n"
            io << "Content-Length: #{smuggled_request.bytesize}\r\n"
            io << "Connection: keep-alive\r\n"
            io << "\r\n"
            io << smuggled_request
          end)

          response.includes?("HTTP/1.1 400").should be_true
          response.includes?("Connection: close").should be_true
          response.includes?("It works!").should be_false
          response.scan(/HTTP\/1\.1/).size.should eq 1
        end
      end
    end

    it "calls the unauthorized handler in case of a Marten::HTTP::Errors::Unauthorized error" do
      output_io = IO::Memory.new
      handler = Marten::Server::Handlers::Error.new
      handler.next = HTTP::Handler::HandlerProc.new do |ctx|
        ctx.response.output = output_io
        raise Marten::HTTP::Errors::Unauthorized.new("This is bad")
      end

      ctx = HTTP::Server::Context.new(
        request: ::HTTP::Request.new(
          method: "GET",
          resource: "/",
          headers: HTTP::Headers{"Host" => "example.com", "Accept-Language" => "FR,en;q=0.5"}
        ),
        response: ::HTTP::Server::Response.new(io: IO::Memory.new)
      )

      handler.call(ctx)

      ctx.response.status_code.should eq 401
      output_io.rewind.gets.not_nil!.includes?("This is bad")
    end

    it "calls the permission denied handler in case of a Marten::HTTP::Errors::PermissionDenied error" do
      output_io = IO::Memory.new
      handler = Marten::Server::Handlers::Error.new
      handler.next = HTTP::Handler::HandlerProc.new do |ctx|
        ctx.response.output = output_io
        raise Marten::HTTP::Errors::PermissionDenied.new("This is bad")
      end

      ctx = HTTP::Server::Context.new(
        request: ::HTTP::Request.new(
          method: "GET",
          resource: "/",
          headers: HTTP::Headers{"Host" => "example.com", "Accept-Language" => "FR,en;q=0.5"}
        ),
        response: ::HTTP::Server::Response.new(io: IO::Memory.new)
      )

      handler.call(ctx)

      output_io.rewind.gets.not_nil!.includes?("This is bad")
    end

    it "calls the server error handler in case of any other error" do
      output_io = IO::Memory.new
      handler = Marten::Server::Handlers::Error.new
      handler.next = HTTP::Handler::HandlerProc.new do |ctx|
        ctx.response.output = output_io
        1 // 0
      end

      ctx = HTTP::Server::Context.new(
        request: ::HTTP::Request.new(
          method: "GET",
          resource: "/",
          headers: HTTP::Headers{"Host" => "example.com", "Accept-Language" => "FR,en;q=0.5"}
        ),
        response: ::HTTP::Server::Response.new(io: IO::Memory.new)
      )

      handler.call(ctx)

      output_io.rewind.gets.not_nil!.includes?("Internal Server Error")
    end
  end
end

module Marten::Server::Handlers::ErrorSpec
  def self.process_requests(raw_requests : String) : String
    handlers = [
      ::HTTP::ErrorHandler.new,
      Marten::Server::Handlers::Logger.new,
      Marten::Server::Handlers::Error.new,
      Marten::Server::Handlers::Middleware.new,
      Marten::Server::Handlers::Routing.new,
    ] of ::HTTP::Handler

    input = IO::Memory.new(raw_requests)
    output = IO::Memory.new
    processor = ::HTTP::Server::RequestProcessor.new(::HTTP::Server.build_middleware(handlers))
    processor.process(input, output)
    output.to_s
  end
end
