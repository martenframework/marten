require "./spec_helper"

describe Marten::Template::FilterExpression do
  describe "::new" do
    it "initializes a filter expression for a simple variable" do
      expr = Marten::Template::FilterExpression.new("foo")
      expr.resolve(Marten::Template::Context{"foo" => "bar"}).should eq "bar"
    end

    it "initializes a filter expression for a simple variable with a single filter without arguments" do
      expr = Marten::Template::FilterExpression.new("foo|upcase")
      expr.resolve(Marten::Template::Context{"foo" => "hello"}).should eq "HELLO"
    end

    it "initializes a filter expression for a simple variable with a single filter with argument" do
      expr = Marten::Template::FilterExpression.new("foo|default:bar")
      expr.resolve(Marten::Template::Context{"foo" => nil, "bar" => 42}).should eq 42
    end

    it "initializes a filter expression with spaces between the filter name and the filter argument" do
      expr = Marten::Template::FilterExpression.new("foo | default : bar")
      expr.resolve(Marten::Template::Context{"foo" => nil, "bar" => 42}).should eq 42
    end

    it "initializes a filter expression with newlines around filter pipes and arguments" do
      expr = Marten::Template::FilterExpression.new("foo\n| default:\nbar\n| upcase")
      expr.resolve(Marten::Template::Context{"foo" => nil, "bar" => "hello"}).should eq "HELLO"
    end

    it "raises if a multi-line filter expression contains unexpected tokens on a new line" do
      expect_raises(Marten::Template::Errors::InvalidSyntax) do
        Marten::Template::FilterExpression.new("foo\nbar")
      end
    end

    it "initializes a filter expression for a simple variable with multiple filters applied" do
      expr = Marten::Template::FilterExpression.new("foo|default:bar|upcase")
      expr.resolve(Marten::Template::Context{"foo" => nil, "bar" => "hello"}).should eq "HELLO"
    end

    it "initializes a filter expression for a simple number literal" do
      expr_1 = Marten::Template::FilterExpression.new("42")
      expr_1.resolve(Marten::Template::Context{"foo" => "bar"}).should eq 42

      expr_2 = Marten::Template::FilterExpression.new("42.44")
      expr_2.resolve(Marten::Template::Context{"foo" => "bar"}).should eq 42.44
    end

    it "initializes a filter expression for a simple number literal with filters" do
      expr_1 = Marten::Template::FilterExpression.new("42 | upcase")
      expr_1.resolve(Marten::Template::Context{"foo" => "bar"}).should eq "42"

      expr_2 = Marten::Template::FilterExpression.new("42.44|upcase")
      expr_2.resolve(Marten::Template::Context{"foo" => "bar"}).should eq "42.44"
    end

    it "initializes a filter expression for a float literal without a leading digit" do
      expr_1 = Marten::Template::FilterExpression.new(".5")
      expr_1.resolve(Marten::Template::Context{"foo" => "bar"}).should eq 0.5

      expr_2 = Marten::Template::FilterExpression.new("-.5")
      expr_2.resolve(Marten::Template::Context{"foo" => "bar"}).should eq -0.5

      expr_3 = Marten::Template::FilterExpression.new("+.5")
      expr_3.resolve(Marten::Template::Context{"foo" => "bar"}).should eq 0.5
    end

    it "initializes a filter expression for a float literal in scientific notation" do
      expr_1 = Marten::Template::FilterExpression.new("1e-10")
      expr_1.resolve(Marten::Template::Context{"foo" => "bar"}).should eq 1e-10

      expr_2 = Marten::Template::FilterExpression.new("1.5E+2")
      expr_2.resolve(Marten::Template::Context{"foo" => "bar"}).should eq 150.0

      expr_3 = Marten::Template::FilterExpression.new("-.5e+10")
      expr_3.resolve(Marten::Template::Context{"foo" => "bar"}).should eq -5_000_000_000.0
    end

    it "initializes a filter expression for a numeric literal used as a filter argument" do
      expr_1 = Marten::Template::FilterExpression.new("foo|default:-.5")
      expr_1.resolve(Marten::Template::Context{"foo" => nil}).should eq -0.5

      expr_2 = Marten::Template::FilterExpression.new("foo|default:1e-10")
      expr_2.resolve(Marten::Template::Context{"foo" => nil}).should eq 1e-10
    end

    it "keeps values that only look numeric as variables" do
      expr_1 = Marten::Template::FilterExpression.new("1.2.3")
      expr_1.resolve(Marten::Template::Context{"1" => {"2" => {"3" => "bar"}}}).should eq "bar"

      expr_2 = Marten::Template::FilterExpression.new("2foo")
      expr_2.resolve(Marten::Template::Context{"2foo" => "bar"}).should eq "bar"

      expr_3 = Marten::Template::FilterExpression.new("1e")
      expr_3.resolve(Marten::Template::Context{"1e" => "bar"}).should eq "bar"
    end

    it "resolves inf, infinity, and nan as variables" do
      %w(inf infinity nan INF Infinity NaN).each do |name|
        context = Marten::Template::Context.new
        context[name] = "value"

        expr = Marten::Template::FilterExpression.new(name)
        expr.resolve(context).should eq "value"
      end
    end

    it "initializes a filter expression for a simple string literal" do
      expr_1 = Marten::Template::FilterExpression.new(%{"foo"})
      expr_1.resolve(Marten::Template::Context{"foo" => "bar"}).should eq "foo"

      expr_2 = Marten::Template::FilterExpression.new(%{'foo'})
      expr_2.resolve(Marten::Template::Context{"foo" => "bar"}).should eq "foo"

      expr_3 = Marten::Template::FilterExpression.new(%{"foo \\"bar\\""})
      expr_3.resolve(Marten::Template::Context{"foo" => "bar"}).should eq %{foo "bar"}

      expr_4 = Marten::Template::FilterExpression.new(%{'foo \\'bar\\''})
      expr_4.resolve(Marten::Template::Context{"foo" => "bar"}).should eq %{foo 'bar'}
    end

    it "initializes a filter expression for a simple string literal with filters" do
      expr_1 = Marten::Template::FilterExpression.new(%{"foo"|upcase})
      expr_1.resolve(Marten::Template::Context{"foo" => "bar"}).should eq "FOO"

      expr_2 = Marten::Template::FilterExpression.new(%{'foo' | upcase})
      expr_2.resolve(Marten::Template::Context{"foo" => "bar"}).should eq "FOO"

      expr_3 = Marten::Template::FilterExpression.new(%{"foo \\"bar\\"" | upcase})
      expr_3.resolve(Marten::Template::Context{"foo" => "bar"}).should eq %{FOO "BAR"}

      expr_4 = Marten::Template::FilterExpression.new(%{'foo \\'bar\\''|upcase})
      expr_4.resolve(Marten::Template::Context{"foo" => "bar"}).should eq %{FOO 'BAR'}
    end

    it "initializes a filter expression for a simple variable ending with a ? character" do
      expr = Marten::Template::FilterExpression.new("foo.bar?")
      expr.resolve(Marten::Template::Context{"foo" => {"bar?" => 42}}).should eq 42
    end

    it "raises if the raw string is not a valid filter expression" do
      expect_raises(
        Marten::Template::Errors::InvalidSyntax,
        "Filter expression contains characters that cannot be parsed properly: test|upcase test|foo bar"
      ) do
        Marten::Template::FilterExpression.new(%{test|upcase test|foo bar})
      end
    end

    it "raises if the raw string contains an invalid variable" do
      expect_raises(
        Marten::Template::Errors::InvalidSyntax,
        "Filter expression does not contain any variable: |test"
      ) do
        Marten::Template::FilterExpression.new("|test")
      end
    end

    it "raises if the filter expression ends with unexpected characters" do
      expect_raises(
        Marten::Template::Errors::InvalidSyntax,
        "Filter expression ends with characters that cannot be parsed properly: foo|upcase|+"
      ) do
        Marten::Template::FilterExpression.new("foo|upcase|+")
      end
    end

    it "raises if a scientific literal has no exponent digits" do
      expect_raises(
        Marten::Template::Errors::InvalidSyntax,
        "Filter expression ends with characters that cannot be parsed properly: 1e-"
      ) do
        Marten::Template::FilterExpression.new("1e-")
      end
    end
  end

  describe "#filter_names" do
    it "returns an empty array when no filters are applied" do
      expr = Marten::Template::FilterExpression.new("foo")
      expr.filter_names.should be_empty
    end

    it "returns the name of a single applied filter" do
      expr = Marten::Template::FilterExpression.new("foo|upcase")
      expr.filter_names.should eq ["upcase"]
    end

    it "returns the names of multiple applied filters" do
      expr = Marten::Template::FilterExpression.new("foo|default:bar|upcase")
      expr.filter_names.should eq ["default", "upcase"]
    end

    it "returns filter names when spaces surround pipes and arguments" do
      expr = Marten::Template::FilterExpression.new("foo | default : bar | upcase")
      expr.filter_names.should eq ["default", "upcase"]
    end

    it "returns filter names when a filter argument contains a pipe character" do
      expr = Marten::Template::FilterExpression.new(%{foo|default:"a|b"|upcase})
      expr.filter_names.should eq ["default", "upcase"]
    end
  end

  describe "#resolve" do
    it "returns the expected value for a simple variable" do
      expr = Marten::Template::FilterExpression.new("foo")
      expr.resolve(Marten::Template::Context{"foo" => "bar"}).should eq "bar"
    end

    it "returns the expected value for a simple variable with a single filter applied" do
      expr = Marten::Template::FilterExpression.new("foo|upcase")
      expr.resolve(Marten::Template::Context{"foo" => "bar"}).should eq "BAR"
    end

    it "returns the expected value for a simple variable with a multiple filters applied" do
      expr = Marten::Template::FilterExpression.new("foo|default:bar|upcase")
      expr.resolve(Marten::Template::Context{"foo" => nil, "bar" => "hello"}).should eq "HELLO"
    end

    it "returns the expected value for a variable with nested lookups" do
      expr = Marten::Template::FilterExpression.new("foo.user.first_name")
      expr.resolve(Marten::Template::Context{"foo" => {"user" => {"first_name" => "bar"}}}).should eq "bar"
    end

    it "returns the expected value for a variable with nested lookups and a single filter applied" do
      expr = Marten::Template::FilterExpression.new("foo.user.first_name | upcase")
      expr.resolve(Marten::Template::Context{"foo" => {"user" => {"first_name" => "bar"}}}).should eq "BAR"
    end

    it "returns the expected value for a variable with nested lookups and multiple filters applied" do
      expr = Marten::Template::FilterExpression.new("foo.user.first_name|default:'hello' | upcase")
      expr.resolve(Marten::Template::Context{"foo" => {"user" => {"first_name" => nil}}}).should eq "HELLO"
    end
  end
end
