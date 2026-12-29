require "./spec_helper"

describe Marten::Conf::GlobalSettings do
  describe "::register_settings_namespace" do
    it "allows to register a specific settings namespace" do
      Marten::Conf::GlobalSettings.settings_namespace_registered?("testing_global_settings_1").should be_false
      Marten::Conf::GlobalSettings.register_settings_namespace("testing_global_settings_1")
      Marten::Conf::GlobalSettings.settings_namespace_registered?("testing_global_settings_1").should be_true
    end

    it "raises if a settings namespace is registered more than once" do
      Marten::Conf::GlobalSettings.register_settings_namespace("testing_global_settings_2")
      expect_raises(Marten::Conf::Errors::InvalidConfiguration) do
        Marten::Conf::GlobalSettings.register_settings_namespace("testing_global_settings_2")
      end
    end
  end

  describe "::settings_namespace_registered?" do
    it "returns true if the passed namespace string is registered" do
      Marten::Conf::GlobalSettings.register_settings_namespace("testing_global_settings_3")
      Marten::Conf::GlobalSettings.settings_namespace_registered?("testing_global_settings_3").should be_true
    end

    it "returns false if the passed namespace string is not registered" do
      Marten::Conf::GlobalSettings.settings_namespace_registered?("testing_global_settings_unknown").should be_false
    end
  end

  describe "#allowed_hosts" do
    it "returns an empty list by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.allowed_hosts.empty?.should be_true
    end

    it "returns the list of allowed hosts if explicitly set" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.allowed_hosts = ["localhost"]
      global_settings.allowed_hosts.should eq ["localhost"]
    end
  end

  describe "#allowed_hosts=" do
    it "allows to set the list of allowed hosts for the application" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.allowed_hosts = ["localhost"]
      global_settings.allowed_hosts.should eq ["localhost"]
    end
  end

  describe "#assets" do
    it "returns the assets configuration" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.assets.should be_a Marten::Conf::GlobalSettings::Assets
    end
  end

  describe "#cache_store" do
    it "returns a memory store by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.cache_store.should be_a Marten::Cache::Store::Memory
    end

    it "returns the configured store" do
      global_settings = Marten::Conf::GlobalSettings.new
      null_store = Marten::Cache::Store::Null.new

      global_settings.cache_store = null_store
      global_settings.cache_store.should eq null_store
    end
  end

  describe "#cache_store=" do
    it "allows to configure the cache store" do
      global_settings = Marten::Conf::GlobalSettings.new
      null_store = Marten::Cache::Store::Null.new

      global_settings.cache_store = null_store
      global_settings.cache_store.should eq null_store
    end
  end

  describe "#content_security_policy" do
    it "returns the content security configuration" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.content_security_policy.should be_a Marten::Conf::GlobalSettings::ContentSecurityPolicy
    end

    it "yiels the content security policy configuration" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.content_security_policy do |csp|
        csp.should be_a Marten::Conf::GlobalSettings::ContentSecurityPolicy
      end
    end
  end

  describe "#csrf" do
    it "returns the CSRF configuration" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.csrf.should be_a Marten::Conf::GlobalSettings::CSRF
    end
  end

  describe "#databases" do
    it "returns an empty list by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.databases.empty?.should be_true
    end

    it "returns the list of configured databases" do
      global_settings = Marten::Conf::GlobalSettings.new

      global_settings.database do |db|
        db.backend = :sqlite
        db.name = "db.sql"
      end

      global_settings.database :other do |db|
        db.backend = :sqlite
        db.name = "other_db.sql"
      end

      global_settings.databases.size.should eq 2

      global_settings.databases[0].id.should eq Marten::DB::Connection::DEFAULT_CONNECTION_NAME
      global_settings.databases[0].backend.should eq "sqlite"
      global_settings.databases[0].name.should eq "db.sql"

      global_settings.databases[1].id.should eq "other"
      global_settings.databases[1].backend.should eq "sqlite"
      global_settings.databases[1].name.should eq "other_db.sql"
    end
  end

  describe "#database_routers" do
    it "returns an empty array by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.database_routers.empty?.should be_true
    end

    it "returns the list of database routers if explicitly set" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.database_routers = [Marten::Conf::GlobalSettingsSpec::TestRouter]
      global_settings.database_routers.should eq [Marten::Conf::GlobalSettingsSpec::TestRouter]
    end
  end

  describe "#database_routers=" do
    it "allows to configure the list of database routers" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.database_routers = [Marten::Conf::GlobalSettingsSpec::TestRouter]
      global_settings.database_routers.should eq [Marten::Conf::GlobalSettingsSpec::TestRouter]
    end
  end

  describe "#database" do
    it "allows to configure the default DB connection" do
      global_settings = Marten::Conf::GlobalSettings.new

      global_settings.database do |db|
        db.backend = :sqlite
        db.name = "db.sql"
      end

      global_settings.databases.size.should eq 1

      global_settings.databases[0].id.should eq Marten::DB::Connection::DEFAULT_CONNECTION_NAME
      global_settings.databases[0].backend.should eq "sqlite"
      global_settings.databases[0].name.should eq "db.sql"
    end

    it "allows to configure the default DB connection using a URL" do
      global_settings = Marten::Conf::GlobalSettings.new

      global_settings.database url: "sqlite://db.sql"

      global_settings.databases.size.should eq 1

      global_settings.databases[0].id.should eq Marten::DB::Connection::DEFAULT_CONNECTION_NAME
      global_settings.databases[0].backend.should eq "sqlite"
      global_settings.databases[0].name.should eq "db.sql"
    end

    it "allows to configure the default DB connection using a URL and a block" do
      global_settings = Marten::Conf::GlobalSettings.new

      global_settings.database url: "sqlite://db.sql" do |db|
        db.options = {
          "journal_mode" => "wal",
        }
      end

      global_settings.databases.size.should eq 1

      global_settings.databases[0].id.should eq Marten::DB::Connection::DEFAULT_CONNECTION_NAME
      global_settings.databases[0].backend.should eq "sqlite"
      global_settings.databases[0].name.should eq "db.sql"
      global_settings.databases[0].options.size.should eq 1
      global_settings.databases[0].options["journal_mode"].should eq "wal"
    end

    it "allows to configure a non-default DB connection" do
      global_settings = Marten::Conf::GlobalSettings.new

      global_settings.database :other do |db|
        db.backend = :sqlite
        db.name = "other_db.sql"
      end

      global_settings.databases.size.should eq 1

      global_settings.databases[0].id.should eq "other"
      global_settings.databases[0].backend.should eq "sqlite"
      global_settings.databases[0].name.should eq "other_db.sql"
    end

    it "allows to configure a non-default DB connection using a URL" do
      global_settings = Marten::Conf::GlobalSettings.new

      global_settings.database :other, url: "sqlite://other_db.sql"
      global_settings.databases.size.should eq 1

      global_settings.databases[0].id.should eq "other"
      global_settings.databases[0].backend.should eq "sqlite"
      global_settings.databases[0].name.should eq "other_db.sql"
    end

    it "allows to configure a non-default DB connection using a URL and a block" do
      global_settings = Marten::Conf::GlobalSettings.new

      global_settings.database :other, url: "sqlite://other_db.sql" do |db|
        db.options = {
          "journal_mode" => "wal",
        }
      end

      global_settings.databases.size.should eq 1

      global_settings.databases[0].id.should eq "other"
      global_settings.databases[0].backend.should eq "sqlite"
      global_settings.databases[0].name.should eq "other_db.sql"
      global_settings.databases[0].options.size.should eq 1
      global_settings.databases[0].options["journal_mode"].should eq "wal"
    end
  end

  describe "#date_input_formats" do
    it "returns the list of default date input formats by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.date_input_formats.should eq(
        [
          "%Y-%m-%d",
          "%m/%d/%Y",
          "%m/%d/%y",
          "%b %d %Y",
          "%b %d, %Y",
          "%d %b %Y",
          "%d %b, %Y",
          "%B %d %Y",
          "%B %d, %Y",
          "%d %B %Y",
          "%d %B, %Y",
        ]
      )
    end

    it "returns the list of configured date input formats" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.date_input_formats = ["%Y-%m-%d"]
      global_settings.date_input_formats.should eq ["%Y-%m-%d"]
    end
  end

  describe "#date_input_formats=" do
    it "allows to configure the list of date input formats" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.date_input_formats = ["%Y-%m-%d"]
      global_settings.date_input_formats.should eq ["%Y-%m-%d"]
    end
  end

  describe "#date_time_input_formats" do
    it "returns the list of default date time input formats by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.date_time_input_formats.should eq(
        [
          "%Y-%m-%d %H:%M:%S",
          "%Y-%m-%d %H:%M:%S.%f",
          "%Y-%m-%d %H:%M",
          "%m/%d/%Y %H:%M:%S",
          "%m/%d/%Y %H:%M:%S.%f",
          "%m/%d/%Y %H:%M",
        ]
      )
    end

    it "returns the list of configured date time input formats" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.date_time_input_formats = ["%Y-%m-%d %H:%M:%S"]
      global_settings.date_time_input_formats.should eq ["%Y-%m-%d %H:%M:%S"]
    end
  end

  describe "#date_time_input_formats=" do
    it "allows to configure the list of date time input formats" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.date_time_input_formats = ["%Y-%m-%d %H:%M:%S"]
      global_settings.date_time_input_formats.should eq ["%Y-%m-%d %H:%M:%S"]
    end
  end

  describe "#debug" do
    it "returns false by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.debug.should be_false
    end

    it "returns true if debug mode is enabled" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.debug = true
      global_settings.debug.should be_true
    end
  end

  describe "#debug?" do
    it "returns false by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.debug?.should be_false
    end

    it "returns true if debug mode is enabled" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.debug = true
      global_settings.debug?.should be_true
    end
  end

  describe "#debug=" do
    it "allows to enable or disable the debug mode" do
      global_settings = Marten::Conf::GlobalSettings.new

      global_settings.debug = true
      global_settings.debug.should be_true

      global_settings.debug = false
      global_settings.debug.should be_false
    end
  end

  describe "#emailing" do
    it "returns the emailing configuration" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.emailing.should be_a Marten::Conf::GlobalSettings::Emailing
    end
  end

  describe "#host" do
    it "returns 127.0.0.1 by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.host.should eq "127.0.0.1"
    end

    it "returns the configured HTTP server host value" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.host = "192.168.1.1"
      global_settings.host.should eq "192.168.1.1"
    end
  end

  describe "#host=" do
    it "allows to configure the HTTP server host" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.host = "192.168.1.1"
      global_settings.host.should eq "192.168.1.1"
    end
  end

  describe "#i18n" do
    it "returns the i18n configuration" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.i18n.should be_a Marten::Conf::GlobalSettings::I18n
    end
  end

  describe "#installed_apps" do
    it "returns an empty array by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.installed_apps.empty?.should be_true
    end

    it "returns the list of installed apps if explicitly set" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.installed_apps = [Marten::Conf::GlobalSettingsSpec::TestAppConfig]
      global_settings.installed_apps.should eq [Marten::Conf::GlobalSettingsSpec::TestAppConfig]
    end
  end

  describe "#installed_apps=" do
    it "allows to configure the list of installed apps" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.installed_apps = [Marten::Conf::GlobalSettingsSpec::TestAppConfig]
      global_settings.installed_apps.should eq [Marten::Conf::GlobalSettingsSpec::TestAppConfig]
    end
  end

  describe "#log_backend" do
    it "returns the IOBackend instance by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.log_backend.should be_a ::Log::IOBackend
    end

    it "sets the expected IOBackend formatter in debug mode" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.debug = true

      io = IO::Memory.new

      global_settings.log_backend.as(Log::IOBackend).formatter.format(
        Log::Entry.new(
          source: "test",
          severity: Log::Severity::Info,
          message: "This is a test",
          data: Log::Metadata.empty,
          exception: nil,
        ),
        io: io,
      )

      io.rewind.gets_to_end.should eq "This is a test"
    end

    it "sets the expected IOBackend formatter in non-debug mode" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.debug = false

      dt = Time.local

      Timecop.freeze(Time.local) do
        io = IO::Memory.new

        global_settings.log_backend.as(Log::IOBackend).formatter.format(
          Log::Entry.new(
            source: "test",
            severity: Log::Severity::Info,
            message: "This is a test",
            data: Log::Metadata.empty,
            exception: nil,
          ),
          io: io,
        )

        io.rewind.gets_to_end.should eq "[I] [#{dt.to_utc}] [Server] This is a test"
      end
    end

    it "returns the configured log backend if explicitly set" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.log_backend = ::Log::MemoryBackend.new
      global_settings.log_backend.should be_a ::Log::MemoryBackend
    end
  end

  describe "#log_backend=" do
    it "allows to set a specific log backend to use" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.log_backend = ::Log::MemoryBackend.new
      global_settings.log_backend.should be_a ::Log::MemoryBackend
    end
  end

  describe "#log_level" do
    it "returns the info log level by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.log_level.should eq Log::Severity::Info
    end

    it "returns the configured log level if explicitly set" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.log_level = Log::Severity::Debug
      global_settings.log_level.should eq Log::Severity::Debug
    end
  end

  describe "#log_level=" do
    it "allows to set a specific log level to use" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.log_level = Log::Severity::Debug
      global_settings.log_level.should eq Log::Severity::Debug
    end
  end

  describe "#main_app_label" do
    it "returns the main app label by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.main_app_label.should eq Marten::Apps::MainConfig::DEFAULT_LABEL
    end

    it "returns the configured main app label if explicitly set" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.main_app_label = "test"
      global_settings.main_app_label.should eq "test"
    end
  end

  describe "#main_app_label=" do
    it "allows to configure the main app label" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.main_app_label = "test"
      global_settings.main_app_label.should eq "test"
    end
  end

  describe "#media_files" do
    it "returns the media files configuration" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.media_files.should be_a Marten::Conf::GlobalSettings::MediaFiles
    end
  end

  describe "#port" do
    it "returns 8000 by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.port.should eq 8000
    end

    it "returns the configured port if explicitly set" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.port = 80
      global_settings.port.should eq 80
    end
  end

  describe "#port=" do
    it "allows to configure the HTTP server port" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.port = 80
      global_settings.port.should eq 80
    end
  end

  describe "#port_reuse" do
    it "returns true by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.port_reuse.should be_true
    end

    it "returns the specific port reuse configuration if explicitly set" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.port_reuse = false
      global_settings.port_reuse.should be_false
    end
  end

  describe "#port_reuse?" do
    it "returns true by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.port_reuse?.should be_true
    end

    it "returns the specific port reuse configuration if explicitly set" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.port_reuse = false
      global_settings.port_reuse?.should be_false
    end
  end

  describe "#port_reuse=" do
    it "allows to configure whether the port_reuse boolean configuration option" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.port_reuse = false
      global_settings.port_reuse.should be_false
    end
  end

  describe "#referrer_policy" do
    it "returns same-origin by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.referrer_policy.should eq "same-origin"
    end

    it "returns the specified Referrer-Policy if explicitly set" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.referrer_policy = "origin"
      global_settings.referrer_policy.should eq "origin"
    end
  end

  describe "#referrer_policy=" do
    it "allows to configure the Referrer-Policy" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.referrer_policy = "origin"
      global_settings.referrer_policy.should eq "origin"
    end
  end

  describe "#cross_origin_opener_policy" do
    it "returns same-origin by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.cross_origin_opener_policy.should eq "same-origin"
    end

    it "returns the specified Cross-Origin-Opener-Policy if explicitly set" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.cross_origin_opener_policy = "same-origin-allow-popups"
      global_settings.cross_origin_opener_policy.should eq "same-origin-allow-popups"
    end
  end

  describe "#cross_origin_opener_policy=" do
    it "allows to configure the Cross-Origin-Opener-Policy" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.cross_origin_opener_policy = "unsafe-none"
      global_settings.cross_origin_opener_policy.should eq "unsafe-none"
    end

    it "allows to configure the Cross-Origin-Opener-Policy using a symbol" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.cross_origin_opener_policy = :"same-origin-allow-popups"
      global_settings.cross_origin_opener_policy.should eq "same-origin-allow-popups"
    end
  end

  describe "#request_max_body_size" do
    it "returns 2621440 by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.request_max_body_size.should eq 2_621_440
    end

    it "returns the specific request max body size if explicitly set" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.request_max_body_size = 500
      global_settings.request_max_body_size.should eq 500
    end
  end

  describe "#request_max_body_size=" do
    it "allows to configure the allowed request max body size" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.request_max_body_size = 500
      global_settings.request_max_body_size.should eq 500
    end

    it "can be set to nil to disable the protection" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.request_max_body_size = nil
      global_settings.request_max_body_size.should be_nil
    end
  end

  describe "#request_max_parameters" do
    it "returns 1000 by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.request_max_parameters.should eq 1000
    end

    it "returns the specific request max parameters limit if explicitly set" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.request_max_parameters = 500
      global_settings.request_max_parameters.should eq 500
    end
  end

  describe "#request_max_parameters=" do
    it "allows to configure the allowed request max parameters" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.request_max_parameters = 500
      global_settings.request_max_parameters.should eq 500
    end

    it "can be set to nil to disable the protection" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.request_max_parameters = nil
      global_settings.request_max_parameters.should be_nil
    end
  end

  describe "#root_path" do
    it "returns nil by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.root_path.should be_nil
    end

    it "returns the configured root path" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.root_path = "/app"
      global_settings.root_path.should eq "/app"
    end
  end

  describe "#root_path=" do
    it "allows to configure the root path from a string" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.root_path = "/app"
      global_settings.root_path.should eq "/app"
    end

    it "allows to configure the root path from a symbol" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.root_path = :"/app"
      global_settings.root_path.should eq "/app"
    end

    it "allows to configure the root path from a path object" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.root_path = Path["/app"]
      global_settings.root_path.should eq "/app"
    end

    it "allows to reset the configured value by specifying nil" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.root_path = "/app"
      global_settings.root_path = nil
      global_settings.root_path.should be_nil
    end
  end

  describe "#secret_key" do
    it "returns an empty string by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.secret_key.should eq ""
    end

    it "returns the secret key if explicitly set" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.secret_key = "not_secret"
      global_settings.secret_key.should eq "not_secret"
    end
  end

  describe "#secret_key=" do
    it "allows to set the secret key of the application" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.secret_key = "secret"
      global_settings.secret_key.should eq "secret"
    end
  end

  describe "#socket" do
    it "returns nil by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.socket.should be_nil
    end

    it "returns the configured socket value" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.socket = "/tmp/marten.sock"
      global_settings.socket.should eq "/tmp/marten.sock"
    end
  end

  describe "#socket=" do
    it "allows to set the socket of the application" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.socket = "/tmp/marten.sock"
      global_settings.socket.should eq "/tmp/marten.sock"
    end
  end

  describe "#sessions" do
    it "returns the sessions configuration" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.sessions.should be_a Marten::Conf::GlobalSettings::Sessions
    end
  end

  describe "#ssl_redirect" do
    it "returns the SSL redirect configuration" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.ssl_redirect.should be_a Marten::Conf::GlobalSettings::SSLRedirect
    end
  end

  describe "#strict_transport_security" do
    it "returns the strict transport security configuration" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.strict_transport_security.should be_a Marten::Conf::GlobalSettings::StrictTransportSecurity
    end
  end

  describe "#templates" do
    it "returns the templates configuration" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.templates.should be_a Marten::Conf::GlobalSettings::Templates
    end
  end

  describe "#time_zone" do
    it "returns a UTC time zone location by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.time_zone.should eq Time::Location.load("UTC")
    end

    it "returns the configured time zone location if explicitly set" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.time_zone = Time::Location.load("Europe/Paris")
      global_settings.time_zone.should eq Time::Location.load("Europe/Paris")
    end
  end

  describe "#time_zone=" do
    it "allows to configure the time zone of the application" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.time_zone = Time::Location.load("America/New_York")
      global_settings.time_zone.should eq Time::Location.load("America/New_York")
    end
  end

  describe "#trailing_slash" do
    it "returns :remove by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.trailing_slash.remove?.should be_true
    end

    it "returns the configured trailing slash behavior if explicitly set" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.trailing_slash = :remove

      global_settings.trailing_slash.remove?.should be_true
    end
  end

  describe "#trailing_slash=" do
    it "allows to configure the trailing slash behavior to :do_nothing" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.trailing_slash = :do_nothing

      global_settings.trailing_slash.do_nothing?.should be_true
    end

    it "allows to configure the trailing slash behavior to :add" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.trailing_slash = :add

      global_settings.trailing_slash.add?.should be_true
    end

    it "allows to configure the trailing slash behavior to :remove" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.trailing_slash = :remove

      global_settings.trailing_slash.remove?.should be_true
    end
  end

  describe "#unsupported_http_method_strategy" do
    it "returns :deny by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.unsupported_http_method_strategy.deny?.should be_true
    end

    it "returns the configured unsupported HTTP method strategy if explicitly set" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.unsupported_http_method_strategy = :hide

      global_settings.unsupported_http_method_strategy.hide?.should be_true
    end
  end

  describe "#unsupported_http_method_strategy=" do
    it "allows to configure the unsupported HTTP method strategy" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.unsupported_http_method_strategy = :hide

      global_settings.unsupported_http_method_strategy.hide?.should be_true
    end
  end

  describe "#use_x_forwarded_host" do
    it "returns false by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.use_x_forwarded_host.should be_false
    end

    it "returns the configured boolean value if explicitly set" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.use_x_forwarded_host = true
      global_settings.use_x_forwarded_host.should be_true
    end
  end

  describe "#use_x_forwarded_host?" do
    it "returns false by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.use_x_forwarded_host?.should be_false
    end

    it "returns the configured boolean value if explicitly set" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.use_x_forwarded_host = true
      global_settings.use_x_forwarded_host?.should be_true
    end
  end

  describe "#use_x_forwarded_host=" do
    it "allows to configure whether the X-Forwarded-Host header should be used" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.use_x_forwarded_host = true
      global_settings.use_x_forwarded_host.should be_true
    end
  end

  describe "#use_x_forwarded_port" do
    it "returns false by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.use_x_forwarded_port.should be_false
    end

    it "returns the configured boolean value if explicitly set" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.use_x_forwarded_port = true
      global_settings.use_x_forwarded_port.should be_true
    end
  end

  describe "#use_x_forwarded_port?" do
    it "returns false by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.use_x_forwarded_port?.should be_false
    end

    it "returns the configured boolean value if explicitly set" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.use_x_forwarded_port = true
      global_settings.use_x_forwarded_port?.should be_true
    end
  end

  describe "#use_x_forwarded_port=" do
    it "allows to configure whether the X-Forwarded-Port header should be used" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.use_x_forwarded_port = true
      global_settings.use_x_forwarded_port.should be_true
    end
  end

  describe "#use_x_forwarded_proto" do
    it "returns false by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.use_x_forwarded_proto.should be_false
    end

    it "returns the configured boolean value if explicitly set" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.use_x_forwarded_proto = true
      global_settings.use_x_forwarded_proto.should be_true
    end
  end

  describe "#use_x_forwarded_proto?" do
    it "returns false by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.use_x_forwarded_proto?.should be_false
    end

    it "returns the configured boolean value if explicitly set" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.use_x_forwarded_proto = true
      global_settings.use_x_forwarded_proto?.should be_true
    end
  end

  describe "#use_x_forwarded_proto=" do
    it "allows to configure whether the X-Forwarded-Proto header should be used" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.use_x_forwarded_proto = true
      global_settings.use_x_forwarded_proto.should be_true
    end
  end

  describe "#parallelism" do
    it "returns 1 by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.parallelism.should eq 1
    end

    it "returns the configured parallelism value if explicitly set" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.parallelism = 4
      global_settings.parallelism.should eq 4
    end

    it "uses the MARTEN_PARALLELISM environment variable when set" do
      original_parallelism = ENV["MARTEN_PARALLELISM"]?
      begin
        ENV["MARTEN_PARALLELISM"] = "4"
        global_settings = Marten::Conf::GlobalSettings.new
        global_settings.parallelism.should eq 4
      ensure
        if original_parallelism
          ENV["MARTEN_PARALLELISM"] = original_parallelism
        else
          ENV.delete("MARTEN_PARALLELISM")
        end
      end
    end

    it "allows an explicit parallelism value to override MARTEN_PARALLELISM" do
      original_parallelism = ENV["MARTEN_PARALLELISM"]?
      begin
        ENV["MARTEN_PARALLELISM"] = "4"
        global_settings = Marten::Conf::GlobalSettings.new
        global_settings.parallelism = 2
        global_settings.parallelism.should eq 2
      ensure
        if original_parallelism
          ENV["MARTEN_PARALLELISM"] = original_parallelism
        else
          ENV.delete("MARTEN_PARALLELISM")
        end
      end
    end
  end

  describe "#parallelism=" do
    it "allows to configure the parallelism value" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.parallelism = 8
      global_settings.parallelism.should eq 8
    end
  end

  describe "#setup" do
    it "raises if the parallelism value is less than 1" do
      global_settings = Marten::Conf::GlobalSettingsSpec::TestGlobalSettings.new
      global_settings.parallelism = 0

      expect_raises(
        Marten::Conf::Errors::InvalidConfiguration,
        "The 'parallelism' setting must be greater than or equal to 1"
      ) do
        global_settings.apply_setup_parallelism
      end
    end

    it "raises if MARTEN_PARALLELISM is less than 1" do
      original_parallelism = ENV["MARTEN_PARALLELISM"]?
      begin
        ENV["MARTEN_PARALLELISM"] = "0"
        global_settings = Marten::Conf::GlobalSettingsSpec::TestGlobalSettings.new

        expect_raises(
          Marten::Conf::Errors::InvalidConfiguration,
          "The 'parallelism' setting must be greater than or equal to 1"
        ) do
          global_settings.apply_setup_parallelism
        end
      ensure
        if original_parallelism
          ENV["MARTEN_PARALLELISM"] = original_parallelism
        else
          ENV.delete("MARTEN_PARALLELISM")
        end
      end
    end
  end

  describe "#handler400" do
    it "#returns Marten::Handlers::Defaults::BadRequest by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.handler400.should eq Marten::Handlers::Defaults::BadRequest
    end

    it "returns the configured handler class if explicitly set" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.handler400 = Marten::Conf::GlobalSettingsSpec::TestHandler
      global_settings.handler400.should eq Marten::Conf::GlobalSettingsSpec::TestHandler
    end
  end

  describe "#handler400=" do
    it "allows to configure the handler class used for bad request responses" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.handler400 = Marten::Conf::GlobalSettingsSpec::TestHandler
      global_settings.handler400.should eq Marten::Conf::GlobalSettingsSpec::TestHandler
    end
  end

  describe "#handler401" do
    it "#returns Marten::Handlers::Defaults::Unauthorized by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.handler401.should eq Marten::Handlers::Defaults::Unauthorized
    end

    it "returns the configured handler class if explicitly set" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.handler401 = Marten::Conf::GlobalSettingsSpec::TestHandler
      global_settings.handler401.should eq Marten::Conf::GlobalSettingsSpec::TestHandler
    end
  end

  describe "#handler401=" do
    it "allows to configure the handler class used for unauthorized responses" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.handler401 = Marten::Conf::GlobalSettingsSpec::TestHandler
      global_settings.handler401.should eq Marten::Conf::GlobalSettingsSpec::TestHandler
    end
  end

  describe "#handler403" do
    it "#returns Marten::Handlers::Defaults::PermissionDenied by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.handler403.should eq Marten::Handlers::Defaults::PermissionDenied
    end

    it "returns the configured handler class if explicitly set" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.handler403 = Marten::Conf::GlobalSettingsSpec::TestHandler
      global_settings.handler403.should eq Marten::Conf::GlobalSettingsSpec::TestHandler
    end
  end

  describe "#handler403=" do
    it "allows to configure the handler class used for permission denied responses" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.handler403 = Marten::Conf::GlobalSettingsSpec::TestHandler
      global_settings.handler403.should eq Marten::Conf::GlobalSettingsSpec::TestHandler
    end
  end

  describe "#handler404" do
    it "#returns Marten::Handlers::Defaults::PageNotFound by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.handler404.should eq Marten::Handlers::Defaults::PageNotFound
    end

    it "returns the configured handler class if explicitly set" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.handler404 = Marten::Conf::GlobalSettingsSpec::TestHandler
      global_settings.handler404.should eq Marten::Conf::GlobalSettingsSpec::TestHandler
    end
  end

  describe "#handler404=" do
    it "allows to configure the handler class used for not found responses" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.handler404 = Marten::Conf::GlobalSettingsSpec::TestHandler
      global_settings.handler404.should eq Marten::Conf::GlobalSettingsSpec::TestHandler
    end
  end

  describe "#handler500" do
    it "#returns Marten::Handlers::Defaults::ServerError by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.handler500.should eq Marten::Handlers::Defaults::ServerError
    end

    it "returns the configured handler class if explicitly set" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.handler500 = Marten::Conf::GlobalSettingsSpec::TestHandler
      global_settings.handler500.should eq Marten::Conf::GlobalSettingsSpec::TestHandler
    end
  end

  describe "#handler500=" do
    it "allows to configure the handler class used for server error responses" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.handler500 = Marten::Conf::GlobalSettingsSpec::TestHandler
      global_settings.handler500.should eq Marten::Conf::GlobalSettingsSpec::TestHandler
    end
  end

  describe "#with_target_env" do
    it "allows to temporarily persist the configured env" do
      settings = Marten::Conf::GlobalSettingsSpec::TestGlobalSettings.new

      settings.target_env.should be_nil

      settings.with_target_env("test") do |s1|
        s1.target_env.should eq "test"

        s1.with_target_env("production") do |s2|
          s2.target_env.should eq "production"
        end

        s1.target_env.should eq "test"
      end

      settings.target_env.should be_nil
    end
  end

  describe "#x_frame_options" do
    it "#returns DENY by default" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.x_frame_options.should eq "DENY"
    end

    it "returns the configured X-Frame-Options header value if explicitly set" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.x_frame_options = "SAMEORIGIN"
      global_settings.x_frame_options.should eq "SAMEORIGIN"
    end
  end

  describe "#x_frame_options=" do
    it "allows to configure the X-Frame-Options header value with a string" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.x_frame_options = "SAMEORIGIN"
      global_settings.x_frame_options.should eq "SAMEORIGIN"
    end

    it "allows to configure the X-Frame-Options header value with a symbol" do
      global_settings = Marten::Conf::GlobalSettings.new
      global_settings.x_frame_options = :SAMEORIGIN
      global_settings.x_frame_options.should eq "SAMEORIGIN"
    end
  end
end

module Marten::Conf::GlobalSettingsSpec
  class TestGlobalSettings < Marten::Conf::GlobalSettings
    getter target_env

    def apply_setup_parallelism
      setup_parallelism
    end
  end

  class TestAppConfig < Marten::App
    label :test
  end

  class TestHandler < Marten::Handlers::Base
    def get
      Marten::HTTP::Response.new("It works!", content_type: "text/plain", status: 200)
    end
  end

  class TestRouter < Marten::DB::Router::Base
  end
end
