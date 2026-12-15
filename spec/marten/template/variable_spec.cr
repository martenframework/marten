require "./spec_helper"

describe Marten::Template::Variable do
  describe "::new" do
    it "can process the nil literal" do
      variable = Marten::Template::Variable.new("nil")
      variable.resolve(Marten::Template::Context{"foo" => "bar"}).raw.should be_nil
    end

    it "can process the true literal" do
      variable = Marten::Template::Variable.new("true")
      variable.resolve(Marten::Template::Context{"foo" => "bar"}).raw.should be_true
    end

    it "can process the false literal" do
      variable = Marten::Template::Variable.new("false")
      variable.resolve(Marten::Template::Context{"foo" => "bar"}).raw.should be_false
    end

    it "can process a number literal" do
      variable_1 = Marten::Template::Variable.new("42")
      variable_1.resolve(Marten::Template::Context{"foo" => "bar"}).should eq 42

      variable_2 = Marten::Template::Variable.new("42.5")
      variable_2.resolve(Marten::Template::Context{"foo" => "bar"}).should eq 42.5
    end

    it "can process a single-quoted string literal" do
      variable_1 = Marten::Template::Variable.new("'foo'")
      variable_1.resolve(Marten::Template::Context{"test" => "test"}).should eq "foo"

      variable_2 = Marten::Template::Variable.new("'foo bar'")
      variable_2.resolve(Marten::Template::Context{"test" => "test"}).should eq "foo bar"

      variable_3 = Marten::Template::Variable.new("'foo \\'bar\\''")
      variable_3.resolve(Marten::Template::Context{"test" => "test"}).should eq %{foo 'bar'}
    end

    it "can process a double-quoted string literal" do
      variable_1 = Marten::Template::Variable.new(%{"foo"})
      variable_1.resolve(Marten::Template::Context{"test" => "test"}).should eq "foo"

      variable_2 = Marten::Template::Variable.new(%{"foo bar"})
      variable_2.resolve(Marten::Template::Context{"test" => "test"}).should eq "foo bar"

      variable_3 = Marten::Template::Variable.new(%{"foo \\"bar\\""})
      variable_3.resolve(Marten::Template::Context{"test" => "test"}).should eq %{foo "bar"}
    end

    it "can process a single variable" do
      variable = Marten::Template::Variable.new("foo")
      variable.resolve(Marten::Template::Context{"foo" => "bar"}).should eq "bar"
    end

    it "can process a variable with nested lookups" do
      variable = Marten::Template::Variable.new("foo.user.first_name")
      variable.resolve(Marten::Template::Context{"foo" => {"user" => {"first_name" => "bar"}}}).should eq "bar"
    end
  end

  describe "#resolve" do
    it "returns the value of an integer literal" do
      variable = Marten::Template::Variable.new("42")
      variable.resolve(Marten::Template::Context{"foo" => "bar"}).should eq 42
      variable.resolve(Marten::Template::Context{"foo" => "bar"}).raw.should be_a Int32
    end

    it "returns the value of a negative integer literal" do
      variable = Marten::Template::Variable.new("-42")
      variable.resolve(Marten::Template::Context{"foo" => "bar"}).should eq -42
      variable.resolve(Marten::Template::Context{"foo" => "bar"}).raw.should be_a Int32
    end

    it "returns an Int32 for integer literals at the Int32 bounds" do
      variable_1 = Marten::Template::Variable.new(Int32::MAX.to_s)
      variable_1.resolve(Marten::Template::Context{"foo" => "bar"}).should eq Int32::MAX
      variable_1.resolve(Marten::Template::Context{"foo" => "bar"}).raw.should be_a Int32

      variable_2 = Marten::Template::Variable.new(Int32::MIN.to_s)
      variable_2.resolve(Marten::Template::Context{"foo" => "bar"}).should eq Int32::MIN
      variable_2.resolve(Marten::Template::Context{"foo" => "bar"}).raw.should be_a Int32
    end

    it "returns an Int64 for integer literals that do not fit in an Int32" do
      above_int32_max = Int32::MAX.to_i64 + 1
      variable_1 = Marten::Template::Variable.new(above_int32_max.to_s)
      variable_1.resolve(Marten::Template::Context{"foo" => "bar"}).should eq above_int32_max
      variable_1.resolve(Marten::Template::Context{"foo" => "bar"}).raw.should be_a Int64

      below_int32_min = Int32::MIN.to_i64 - 1
      variable_2 = Marten::Template::Variable.new(below_int32_min.to_s)
      variable_2.resolve(Marten::Template::Context{"foo" => "bar"}).should eq below_int32_min
      variable_2.resolve(Marten::Template::Context{"foo" => "bar"}).raw.should be_a Int64
    end

    it "returns an Int64 for integer literals at the Int64 bounds" do
      variable_1 = Marten::Template::Variable.new(Int64::MAX.to_s)
      variable_1.resolve(Marten::Template::Context{"foo" => "bar"}).should eq Int64::MAX
      variable_1.resolve(Marten::Template::Context{"foo" => "bar"}).raw.should be_a Int64

      variable_2 = Marten::Template::Variable.new(Int64::MIN.to_s)
      variable_2.resolve(Marten::Template::Context{"foo" => "bar"}).should eq Int64::MIN
      variable_2.resolve(Marten::Template::Context{"foo" => "bar"}).raw.should be_a Int64
    end

    it "preserves integer literals that are not exactly representable as floats" do
      literal = 9_007_199_254_740_993_i64
      variable = Marten::Template::Variable.new(literal.to_s)
      variable.resolve(Marten::Template::Context{"foo" => "bar"}).should eq literal
      variable.resolve(Marten::Template::Context{"foo" => "bar"}).raw.should be_a Int64
    end

    it "returns a float for an integer literal that does not fit in an Int64" do
      literal = "9223372036854775808"
      variable = Marten::Template::Variable.new(literal)
      variable.resolve(Marten::Template::Context{"foo" => "bar"}).raw.should be_a Float64
      variable.resolve(Marten::Template::Context{"foo" => "bar"}).should eq literal.to_f
    end

    it "returns the value of a float literal" do
      variable = Marten::Template::Variable.new("42.44")
      variable.resolve(Marten::Template::Context{"foo" => "bar"}).should eq 42.44
    end

    it "returns the value of a negative float literal" do
      variable = Marten::Template::Variable.new("-42.44")
      variable.resolve(Marten::Template::Context{"foo" => "bar"}).should eq -42.44
      variable.resolve(Marten::Template::Context{"foo" => "bar"}).raw.should be_a Float64
    end

    it "returns the value of a float literal without a leading digit" do
      variable_1 = Marten::Template::Variable.new(".5")
      variable_1.resolve(Marten::Template::Context{"foo" => "bar"}).should eq 0.5
      variable_1.resolve(Marten::Template::Context{"foo" => "bar"}).raw.should be_a Float64

      variable_2 = Marten::Template::Variable.new("-.5")
      variable_2.resolve(Marten::Template::Context{"foo" => "bar"}).should eq -0.5

      variable_3 = Marten::Template::Variable.new("+.5")
      variable_3.resolve(Marten::Template::Context{"foo" => "bar"}).should eq 0.5
    end

    it "returns the value of a float literal in scientific notation" do
      variable_1 = Marten::Template::Variable.new("1e-10")
      variable_1.resolve(Marten::Template::Context{"foo" => "bar"}).should eq 1e-10
      variable_1.resolve(Marten::Template::Context{"foo" => "bar"}).raw.should be_a Float64

      variable_2 = Marten::Template::Variable.new("1.5E+2")
      variable_2.resolve(Marten::Template::Context{"foo" => "bar"}).should eq 150.0

      variable_3 = Marten::Template::Variable.new("-.5e+10")
      variable_3.resolve(Marten::Template::Context{"foo" => "bar"}).should eq -5_000_000_000.0
    end

    it "resolves inf, infinity, and nan as variables" do
      %w(inf Inf INF infinity Infinity INFINITY nan NaN NAN).each do |name|
        context = Marten::Template::Context.new
        context[name] = "value"

        variable = Marten::Template::Variable.new(name)
        variable.resolve(context).should eq "value"
      end
    end

    it "resolves signed inf, infinity, and nan spellings as variables" do
      %w(+inf -inf +infinity -infinity +nan -NaN).each do |name|
        variable = Marten::Template::Variable.new(name)
        variable.resolve(Marten::Template::Context.new).raw.should be_nil
      end
    end

    it "returns the value of a string literal" do
      variable_1 = Marten::Template::Variable.new(%{"foo"})
      variable_1.resolve(Marten::Template::Context{"test" => "test"}).should eq "foo"

      variable_2 = Marten::Template::Variable.new("'foo'")
      variable_2.resolve(Marten::Template::Context{"test" => "test"}).should eq "foo"
    end

    it "returns the value of a simple variable" do
      variable = Marten::Template::Variable.new("foo")
      variable.resolve(Marten::Template::Context{"foo" => "bar"}).should eq "bar"
    end

    it "returns the value of a variable with multiple lookups" do
      variable = Marten::Template::Variable.new("foo.user.first_name")
      variable.resolve(Marten::Template::Context{"foo" => {"user" => {"first_name" => "bar"}}}).should eq "bar"
    end

    it "returns nil string value if a single variable is not in the context by default" do
      variable = Marten::Template::Variable.new("foo")

      variable.resolve(Marten::Template::Context{"text" => "xyz"}).raw.should be_nil
    end

    it "returns nil string if a lookup is not found for a variable that is in the context by default" do
      variable = Marten::Template::Variable.new("foo.user.last_name")

      variable.resolve(Marten::Template::Context{"foo" => {"user" => {"first_name" => "bar"}}}).raw.should be_nil
    end

    it "raises if a single variable is not in the context when the strict variables mode is on" do
      with_overridden_setting("templates.strict_variables", true) do
        variable = Marten::Template::Variable.new("foo")

        expect_raises(Marten::Template::Errors::UnknownVariable) do
          variable.resolve(Marten::Template::Context{"text" => "xyz"})
        end
      end
    end

    it "raises if a lookup is not found for a variable that is in the context when the strict variables mode is on" do
      with_overridden_setting("templates.strict_variables", true) do
        variable = Marten::Template::Variable.new("foo.user.last_name")

        expect_raises(Marten::Template::Errors::UnknownVariable) do
          variable.resolve(Marten::Template::Context{"foo" => {"user" => {"first_name" => "bar"}}})
        end
      end
    end
  end
end
