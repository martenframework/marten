module Marten
  module Conf
    # Defines the global settings of a Marten web application.
    class GlobalSettings
      @@registered_settings_namespaces = [] of String

      @cache_store : Cache::Store::Base
      @handler400 : Handlers::Base.class
      @handler401 : Handlers::Base.class
      @handler403 : Handlers::Base.class
      @handler404 : Handlers::Base.class
      @handler500 : Handlers::Base.class
      @log_backend : ::Log::Backend | Nil
      @request_max_body_size : Nil | Int64
      @request_max_parameters : Nil | Int32
      @root_path : String?
      @socket : String?
      @target_env : String?
      @trailing_slash : TrailingSlash
      @unsupported_http_method_strategy : UnsupportedHttpMethodStrategy
      @parallelism : Int32

      # Returns the explicit list of allowed hosts for the application.
      getter allowed_hosts

      # Returns the global cache store.
      getter cache_store

      # Returns the default value to use for the Cross-Origin-Opener-Policy header.
      #
      # The value of this setting will be used by the `Marten::Middleware::CrossOriginOpenerPolicy` middleware when
      # inserting the Cross-Origin-Opener-Policy header in HTTP responses.
      getter cross_origin_opener_policy

      # Returns the application database configurations.
      getter databases

      # Returns the list of database routers used by the application.
      getter database_routers

      # Returns the list of default date input formats.
      #
      # The list of default date input formats is used by the `Marten::Schema::Field::Date` schema field to parse date
      # values from strings. Note that the date input formats coming from locales will be used with priority over this
      # default list.
      getter date_input_formats

      # Returns the list of default date time input formats.
      #
      # The list of default date time input formats is used by the `Marten::Schema::Field::DateTime` schema field to
      # parse date time values from strings. Note that the date time input formats coming from locales will be used with
      # priority over this default list.
      getter date_time_input_formats

      # Returns a boolean indicating whether the application runs in debug mode.
      getter debug

      # :ditto:
      getter? debug

      # Returns the configured handler class that should generate responses for Bad Request responses (HTTP 400).
      getter handler400

      # Returns the configured handler class that should generate responses for Unauthorized responses (HTTP 401).
      getter handler401

      # Returns the configured handler class that should generate responses for Permission Denied responses (HTTP 403).
      getter handler403

      # Returns the configured handler class that should generate responses for Not Found responses (HTTP 404).
      getter handler404

      # Returns the configured handler class that should generate responses for Internal Error responses (HTTP 500).
      getter handler500

      # Returns the host the HTTP server running the application will be listening on.
      getter host

      # Returns the third-party applications used by the project.
      getter installed_apps

      # The default log level used by the application.
      getter log_level

      # Returns the label of the main application.
      getter main_app_label

      # Returns the list of middlewares used by the application.
      getter middleware

      # Returns the port the HTTP server running the application will be listening on.
      getter port

      # Returns a boolean indicating whether multiple processes can bind to the same HTTP server port.
      getter port_reuse

      # :ditto:
      getter? port_reuse

      # Returns the default value to use for the Referrer-Policy header.
      #
      # The value of this setting will be used by the `Marten::Middleware::ReferrerPolicy` middleware when inserting the
      # Referrer-Policy header in HTTP responses.
      getter referrer_policy

      # Returns the maximum allowed size of a request body in bytes.
      getter request_max_body_size

      # Returns the maximum number of allowed parameters per request (such as GET or POST parameters).
      getter request_max_parameters

      # Returns the root path of the application.
      getter root_path

      # Returns the secret key of the application.
      getter secret_key

      # Returns the socket the HTTP server running the application will be listening on.
      getter socket

      # Returns the default time zone used by the application when it comes to display date times.
      getter time_zone

      # Returns the trailing slash strategy.
      getter trailing_slash

      # Returns the strategy to use when an unsupported HTTP method is encountered.
      getter unsupported_http_method_strategy

      # Returns a boolean indicating whether the X-Forwarded-Host header is used to look for the host.
      getter use_x_forwarded_host

      # :ditto:
      getter? use_x_forwarded_host

      # Returns a boolean indicating if the X-Forwarded-Port header is used to determine the port of a request.
      getter use_x_forwarded_port

      # :ditto:
      getter? use_x_forwarded_port

      # Returns a boolean indicating if the X-Forwarded-Proto header is used to determine whether a request is secure.
      getter use_x_forwarded_proto

      # :ditto:
      getter? use_x_forwarded_proto

      # Returns the maximum parallelism of the default Crystal execution context.
      #
      # This value is applied when starting the HTTP server via `Marten.start`. A value of `1` keeps the default
      # concurrent-only behavior. Values greater than `1` require Crystal 1.21 or later.
      #
      # The initial value is read from the `MARTEN_PARALLELISM` environment variable when set, and otherwise defaults
      # to `1`.
      getter parallelism

      # Returns the value to use for the X-Frame-Options header when the associated middleware is used.
      #
      # The value of this setting will be used by the `Marten::Middleware::XFrameOptions` middleware when inserting the
      # X-Frame-Options header in HTTP responses.
      getter x_frame_options

      # Allows to set the explicit list of allowed hosts for the application.
      #
      # The application has to be explicitly configured to serve a list of allowed hosts. This is to mitigate HTTP Host
      # header attacks.
      setter allowed_hosts

      # Allows to set the global cache store.
      setter cache_store

      # Allows to set the list of default date input formats.
      setter date_input_formats

      # Allows to set the list of default date time input formats.
      setter date_time_input_formats

      # Allows to activate or deactivate debug mode.
      setter debug

      # Allows to set the handler class that should generate responses for Bad Request responses (HTTP 400).
      setter handler400

      # Allows to set the handler class that should generate responses for Unauthorized responses (HTTP 401).
      setter handler401

      # Allows to set the handler class that should generate responses for Permission Denied responses (HTTP 403).
      setter handler403

      # Allows to set the handler class that should generate responses for Not Found responses (HTTP 404).
      setter handler404

      # Allows to set the handler class that should generate responses for Internal Error responses (HTTP 500).
      setter handler500

      # Allows to set the host the HTTP server running the application will be listening on.
      setter host

      # Allows to set the default log level that will be used by the application (defaults to info).
      setter log_level

      # Allows to set the label of the main application.
      setter main_app_label

      # Allows to set the port the HTTP server running the application will be listening on.
      setter port

      # Allows to indicate whether multiple processes can bind to the same HTTP server port.
      setter port_reuse

      # Allows to set the default value to use for the Referrer-Policy header.
      #
      # This value will be used by the `Marten::Middleware::ReferrerPolicy` middleware when inserting the
      # Referrer-Policy header in HTTP responses.
      setter referrer_policy

      # Allows to set the maximum number of allowed parameters per request (such as GET or POST parameters).
      #
      # This maximum limit is used to prevent large requests that could be used in the context of DOS attacks. Setting
      # this value to `nil` will disable this behaviour.
      setter request_max_parameters

      # Allows to set the secret key of the application.
      #
      # The secret key will be used provide cryptographic signing. It should be unique and unpredictable.
      setter secret_key

      # Allows to set the socket the HTTP server running the application will be listening on.
      setter socket

      # Allows to set the default time zone used by the application when it comes to display date times.
      setter time_zone

      # Allows to configure the trailing slash strategy.
      #
      # The trailing slash strategy is used to determine how the application should handle trailing slashes in URLs. The
      # default strategy is `:remove`, which means that the application will issue redirects for unresolved URLs ending
      # with a trailing slash in order to remove it.
      # The other available strategies are `:add` and `:remove`, which will respectively add or remove trailing slashes
      # from URLs if they can't be found.
      setter trailing_slash

      # Allows to set the strategy to use when an unsupported HTTP method is encountered.
      #
      # The default strategy is `:deny`, which means that the application will return a 405 Method Not Allowed response
      # when an unsupported HTTP method is encountered. The other available strategy is `:hide`, which will results in
      # 404 Not Found responses being returned instead.
      setter unsupported_http_method_strategy

      # Allows to set whether the X-Forwarded-Host header is used to look for the host.
      setter use_x_forwarded_host

      # Allows to set whether the X-Forwarded-Port header is used to determine the port of a request.
      setter use_x_forwarded_port

      # Allows to set whether the X-Forwarded-Proto header should be used to determine whether a request is secure.
      setter use_x_forwarded_proto

      # Allows to set the maximum parallelism of the default Crystal execution context.
      #
      # This value is applied when starting the HTTP server via `Marten.start`. A value of `1` keeps the default
      # concurrent-only behavior. Values greater than `1` require Crystal 1.21 or later.
      #
      # Unless overridden, the initial value comes from the `MARTEN_PARALLELISM` environment variable when set.
      setter parallelism

      # :nodoc:
      def self.register_settings_namespace(ns : String)
        if settings_namespace_registered?(ns)
          raise Errors::InvalidConfiguration.new("Setting namespace '#{ns}' is defined more than once")
        end

        @@registered_settings_namespaces << ns
      end

      # :nodoc:
      def self.settings_namespace_registered?(ns : String) : Bool
        @@registered_settings_namespaces.includes?(ns)
      end

      def initialize
        @allowed_hosts = [] of String
        @cache_store = Cache::Store::Memory.new
        @cross_origin_opener_policy = "same-origin"
        @databases = [] of Database
        @database_routers = Array(Marten::DB::Router::Base.class).new
        @date_input_formats = [
          "%Y-%m-%d",  # '2024-10-25'
          "%m/%d/%Y",  # '10/25/2024'
          "%m/%d/%y",  # '10/25/06'
          "%b %d %Y",  # 'Oct 25 2024'
          "%b %d, %Y", # 'Oct 25, 2024'
          "%d %b %Y",  # '25 Oct 2024'
          "%d %b, %Y", # '25 Oct, 2024'
          "%B %d %Y",  # 'October 25 2024'
          "%B %d, %Y", # 'October 25, 2024'
          "%d %B %Y",  # '25 October 2024'
          "%d %B, %Y", # '25 October, 2024'
        ]
        @date_time_input_formats = [
          "%Y-%m-%d %H:%M:%S",    # '2024-10-25 14:30:00'
          "%Y-%m-%d %H:%M:%S.%f", # '2024-10-25 14:30:00.000000'
          "%Y-%m-%d %H:%M",       # '2024-10-25 14:30'
          "%m/%d/%Y %H:%M:%S",    # '10/25/2024 14:30:00'
          "%m/%d/%Y %H:%M:%S.%f", # '10/25/2024 14:30:00.000000'
          "%m/%d/%Y %H:%M",       # '10/25/2024 14:30'
        ]
        @debug = false
        @handler400 = Handlers::Defaults::BadRequest
        @handler401 = Handlers::Defaults::Unauthorized
        @handler403 = Handlers::Defaults::PermissionDenied
        @handler404 = Handlers::Defaults::PageNotFound
        @handler500 = Handlers::Defaults::ServerError
        @host = "127.0.0.1"
        @installed_apps = Array(Marten::Apps::Config.class).new
        @log_level = ::Log::Severity::Info
        @main_app_label = Apps::MainConfig::DEFAULT_LABEL
        @middleware = Array(Marten::Middleware.class).new
        @parallelism = ENV["MARTEN_PARALLELISM"]?.try(&.to_i?) || 1
        @port = 8000
        @port_reuse = true
        @referrer_policy = "same-origin"
        @request_max_body_size = 2_621_440
        @request_max_parameters = 1000
        @secret_key = ""
        @socket = nil
        @time_zone = Time::Location.load("UTC")
        @trailing_slash = :remove
        @unsupported_http_method_strategy = :deny
        @use_x_forwarded_host = false
        @use_x_forwarded_port = false
        @use_x_forwarded_proto = false
        @x_frame_options = "DENY"
      end

      # Provides access to assets settings.
      def assets
        @assets ||= GlobalSettings::Assets.new
      end

      # Provides access to the content security policy settings.
      #
      # These setting values will be used by the `Marten::Middleware::ContentSecurityPolicy` middleware when inserting
      # the Content-Security-Policy header in HTTP responses.
      def content_security_policy
        @content_security_policy ||= GlobalSettings::ContentSecurityPolicy.new
      end

      # :ditto:
      def content_security_policy(&)
        yield content_security_policy
      end

      # Provides access to request forgery protection settings.
      def csrf
        @csrf ||= GlobalSettings::CSRF.new
      end

      # Allows to configure a specific database connection for the application using a connection URL.
      def database(id = DB::Connection::DEFAULT_CONNECTION_NAME, url : String | Nil = nil)
        database(id, url) do |_|
        end
      end

      # Allows to configure a specific database connection for the application using a connection URL or a block.
      def database(id = DB::Connection::DEFAULT_CONNECTION_NAME, url : String | Nil = nil, &)
        db_config = @databases.find { |d| d.id.to_s == id.to_s }
        not_yet_defined = db_config.nil?
        db_config = Database.new(id.to_s) if db_config.nil?
        db_config.not_nil!.with_target_env(@target_env) do |db_config_with_target_env|
          db_config.from_url(url) if url
          yield db_config_with_target_env
        end
        @databases << db_config if not_yet_defined
      end

      # Allows to define the list of database routers used by the application.
      #
      # Database routers are consulted in order when resolving which database should be used for a given model
      # operation. Each router should inherit from `Marten::DB::Router::Base`.
      def database_routers=(v)
        @database_routers = Array(Marten::DB::Router::Base.class).new
        @database_routers.concat(v)
      end

      # Provides access to emailing settings.
      def emailing
        @emailing ||= GlobalSettings::Emailing.new
      end

      # Provides access to internationalization settings.
      def i18n
        @i18n ||= GlobalSettings::I18n.new
      end

      # Allows to define the third-party applications used by the project.
      def installed_apps=(v)
        @installed_apps = Array(Marten::Apps::Config.class).new
        @installed_apps.concat(v)
      end

      # Returns the log backend used by the application.
      def log_backend
        @log_backend ||= if debug?
                           ::Log::IOBackend.new(
                             formatter: ::Log::Formatter.new do |entry, io|
                               io << entry.message
                             end
                           )
                         else
                           ::Log::IOBackend.new(
                             formatter: ::Log::Formatter.new do |entry, io|
                               io << "[#{entry.severity.to_s[0]}] "
                               io << "[#{entry.timestamp.to_utc}] "
                               io << "[Server] "
                               io << entry.message

                               entry.data.each do |k, v|
                                 io << "\n  #{k}: #{v}"
                               end
                             end
                           )
                         end
      end

      # Allows to set the log backend used by the application.
      def log_backend=(log_backend : ::Log::Backend)
        @log_backend = log_backend
      end

      # Provides access to media files settings.
      def media_files
        @media_files ||= GlobalSettings::MediaFiles.new
      end

      # Provides access to method overriding settings.
      def method_override
        @method_override ||= GlobalSettings::MethodOverride.new
      end

      # Allows to define the list of middlewares used by the application.
      def middleware=(v)
        @middleware = Array(Marten::Middleware.class).new
        @middleware.concat(v)
      end

      # Allows to set the maximum allowed size of a request body in bytes.
      #
      # This maximum limit is used to prevent large requests that could be used in the context of DOS attacks. Setting
      # this value to `nil` will disable this behaviour.
      def request_max_body_size=(value : Int | Nil)
        @request_max_body_size = value.try(&.to_i64)
      end

      # Allows to set the root path of the application.
      #
      # The root path of the application specifies the actual location of the project sources in your system. This can
      # prove helpful in scenarios where the project was compiled in a specific location different from the final
      # destination where the project sources are copied. For instance, platforms like Heroku often fall under this
      # category. By configuring the root path, you can ensure that your application correctly locates the required
      # project sources and avoids any discrepancies arising from inconsistent source paths. This can prevent issues
      # related to missing dependencies or missing app-related files (eg. locales or templates) and make your
      # application more robust and reliable.
      def root_path=(path : Nil | Path | String | Symbol)
        @root_path = path.try(&.to_s)
      end

      # Provides access to sessions settings.
      def sessions
        @sessions ||= GlobalSettings::Sessions.new
      end

      # Provides access to SSL redirect settings.
      def ssl_redirect
        @ssl_redirect ||= GlobalSettings::SSLRedirect.new
      end

      # Provides access to strict transport security settings.
      def strict_transport_security
        @strict_transport_security ||= GlobalSettings::StrictTransportSecurity.new
      end

      # Provides access to templates settings.
      def templates
        @templates ||= GlobalSettings::Templates.new
      end

      # :nodoc:
      def with_target_env(target_env : String?, &)
        current_target_env = @target_env
        @target_env = target_env
        yield self
      ensure
        @target_env = current_target_env
      end

      # Allows to set the value to use for the Cross-Origin-Opener-Policy header when the associated middleware is used.
      #
      # This value will be used by the `Marten::Middleware::CrossOriginOpenerPolicy` middleware when inserting the
      # Cross-Origin-Opener-Policy header in HTTP responses.
      def cross_origin_opener_policy=(cross_origin_opener_policy : String | Symbol)
        @cross_origin_opener_policy = cross_origin_opener_policy.to_s
      end

      # Allows to set the value to use for the X-Frame-Options header when the associated middleware is used.
      #
      # This value will be used by the `Marten::Middleware::XFrameOptions` middleware when inserting the
      # X-Frame-Options header in HTTP responses.
      def x_frame_options=(x_frame_options : String | Symbol)
        @x_frame_options = x_frame_options.to_s
      end

      protected def setup
        setup_log_backend
        setup_main_app_label
        setup_db_connections
        setup_parallelism
      end

      private def setup_log_backend
        ::Log.setup(log_level, log_backend)
      end

      private def setup_db_connections
        databases.each do |db_config|
          db_config.validate
          DB::Connection.register(db_config)
        end

        sessions.validate
      end

      private def setup_main_app_label
        Apps::MainConfig.label(main_app_label)
      end

      protected def setup_parallelism
        if parallelism < 1
          raise Errors::InvalidConfiguration.new("The 'parallelism' setting must be greater than or equal to 1")
        end
      end
    end
  end
end
