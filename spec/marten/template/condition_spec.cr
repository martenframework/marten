require "./spec_helper"

describe Marten::Template::Condition do
  describe "#expression" do
    it "returns the right token for a given right binding power" do
      condition = Marten::Template::Condition.new(["var1", "||", "var2"])
      token = condition.expression(0)
      token.should be_a Marten::Template::Condition::Token::Operator::Or
    end
  end

  describe "#parse" do
    it "is able to process an or expression" do
      condition = Marten::Template::Condition.new(["var1", "||", "var2"])
      token = condition.parse

      token.eval(Marten::Template::Context{"var1" => false, "var2" => false}).truthy?.should be_false
      token.eval(Marten::Template::Context{"var1" => false, "var2" => true}).truthy?.should be_true
      token.eval(Marten::Template::Context{"var1" => true, "var2" => false}).truthy?.should be_true
      token.eval(Marten::Template::Context{"var1" => true, "var2" => true}).truthy?.should be_true
    end

    it "is able to process an and expression" do
      condition = Marten::Template::Condition.new(["var1", "&&", "var2"])
      token = condition.parse

      token.eval(Marten::Template::Context{"var1" => false, "var2" => false}).truthy?.should be_false
      token.eval(Marten::Template::Context{"var1" => false, "var2" => true}).truthy?.should be_false
      token.eval(Marten::Template::Context{"var1" => true, "var2" => false}).truthy?.should be_false
      token.eval(Marten::Template::Context{"var1" => true, "var2" => true}).truthy?.should be_true
    end

    it "is able to process a not expression" do
      condition = Marten::Template::Condition.new(["not", "var1"])
      token = condition.parse

      token.eval(Marten::Template::Context{"var1" => true}).truthy?.should be_false
      token.eval(Marten::Template::Context{"var1" => false}).truthy?.should be_true
    end

    it "is able to process an expression containing a negated value" do
      condition = Marten::Template::Condition.new(["!var1"])
      token = condition.parse

      token.eval(Marten::Template::Context{"var1" => true}).truthy?.should be_false
      token.eval(Marten::Template::Context{"var1" => false}).truthy?.should be_true
    end

    it "is able to process an expression containing a value that is negated multiple times" do
      condition_1 = Marten::Template::Condition.new(["!!var1"])
      token_1 = condition_1.parse
      token_1.eval(Marten::Template::Context{"var1" => true}).truthy?.should be_true
      token_1.eval(Marten::Template::Context{"var1" => false}).truthy?.should be_false

      condition_2 = Marten::Template::Condition.new(["!!!var1"])
      token_2 = condition_2.parse
      token_2.eval(Marten::Template::Context{"var1" => true}).truthy?.should be_false
      token_2.eval(Marten::Template::Context{"var1" => false}).truthy?.should be_true
    end

    it "is able to process an or expression containing negated variables" do
      condition = Marten::Template::Condition.new(["var1", "||", "!var2"])
      token = condition.parse

      token.eval(Marten::Template::Context{"var1" => false, "var2" => false}).truthy?.should be_true
      token.eval(Marten::Template::Context{"var1" => false, "var2" => true}).truthy?.should be_false
      token.eval(Marten::Template::Context{"var1" => true, "var2" => false}).truthy?.should be_true
      token.eval(Marten::Template::Context{"var1" => true, "var2" => true}).truthy?.should be_true
    end

    it "is able to process an equal expression" do
      condition = Marten::Template::Condition.new(["var1", "==", "var2"])
      token = condition.parse

      token.eval(Marten::Template::Context{"var1" => 42, "var2" => 42}).truthy?.should be_true
      token.eval(Marten::Template::Context{"var1" => 42, "var2" => nil}).truthy?.should be_false
    end

    it "is able to process a not equal expression" do
      condition = Marten::Template::Condition.new(["var1", "!=", "var2"])
      token = condition.parse

      token.eval(Marten::Template::Context{"var1" => 42, "var2" => 42}).truthy?.should be_false
      token.eval(Marten::Template::Context{"var1" => 42, "var2" => nil}).truthy?.should be_true
    end

    it "is able to process a greater than expression" do
      condition = Marten::Template::Condition.new(["var1", ">", "var2"])
      token = condition.parse

      token.eval(Marten::Template::Context{"var1" => 42, "var2" => 42}).truthy?.should be_false
      token.eval(Marten::Template::Context{"var1" => 42, "var2" => 4}).truthy?.should be_true
    end

    it "is able to process a greater than or equal expression" do
      condition = Marten::Template::Condition.new(["var1", ">=", "var2"])
      token = condition.parse

      token.eval(Marten::Template::Context{"var1" => 42, "var2" => 42}).truthy?.should be_true
      token.eval(Marten::Template::Context{"var1" => 42, "var2" => 4}).truthy?.should be_true
      token.eval(Marten::Template::Context{"var1" => 12, "var2" => 42}).truthy?.should be_false
    end

    it "is able to process a less than expression" do
      condition = Marten::Template::Condition.new(["var1", "<", "var2"])
      token = condition.parse

      token.eval(Marten::Template::Context{"var1" => 42, "var2" => 42}).truthy?.should be_false
      token.eval(Marten::Template::Context{"var1" => 42, "var2" => 4}).truthy?.should be_false
      token.eval(Marten::Template::Context{"var1" => 12, "var2" => 42}).truthy?.should be_true
    end

    it "is able to process a less than or equal expression" do
      condition = Marten::Template::Condition.new(["var1", "<=", "var2"])
      token = condition.parse

      token.eval(Marten::Template::Context{"var1" => 42, "var2" => 42}).truthy?.should be_true
      token.eval(Marten::Template::Context{"var1" => 42, "var2" => 4}).truthy?.should be_false
      token.eval(Marten::Template::Context{"var1" => 12, "var2" => 42}).truthy?.should be_true
    end

    it "is able to process an in expression" do
      condition = Marten::Template::Condition.new(["var1", "in", "var2"])
      token = condition.parse

      token.eval(Marten::Template::Context{"var1" => "foo", "var2" => ["foo", "bar"]}).truthy?.should be_true
      token.eval(Marten::Template::Context{"var1" => 42, "var2" => [1, 2, 42, 5]}).truthy?.should be_true
      token.eval(Marten::Template::Context{"var1" => "test", "var2" => ["foo", "bar"]}).truthy?.should be_false
      token.eval(Marten::Template::Context{"var1" => 12, "var2" => [1, 2, 42, 5]}).truthy?.should be_false
      token.eval(Marten::Template::Context{"var1" => "Top 10", "var2" => "The Top 10 articles"}).truthy?.should be_true
      token.eval(Marten::Template::Context{"var1" => "Top 10", "var2" => "Other title"}).truthy?.should be_false
    end

    it "does not treat an exclamation mark after a newline in a string literal as negation" do
      condition = Marten::Template::Condition.new(["var1", "==", %{"hello\n!world"}])
      token = condition.parse

      token.eval(Marten::Template::Context{"var1" => "hello\n!world"}).truthy?.should be_true
      token.eval(Marten::Template::Context{"var1" => "other"}).truthy?.should be_false
    end
  end
end
