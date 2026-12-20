require "./spec_helper"

describe Marten::Template::Parser do
  around_each do |t|
    original_debug = Marten.settings.debug
    t.run
    Marten.settings.debug = original_debug
  end

  describe "#encountered_block_names" do
    it "returns an empty array by default" do
      parser = Marten::Template::Parser.new("Hello!")
      parser.encountered_block_names.should be_empty
      parser.parse
      parser.encountered_block_names.should be_empty
    end

    it "returns an array containing the encountered blocks if the template source contains blocks" do
      parser = Marten::Template::Parser.new(
        <<-TEMPLATE
          {% block title %}
          Hello
          {% endblock title %}

          {% block body %}
          Hello
          {% endblock body %}
          TEMPLATE
      )

      parser.parse
      parser.encountered_block_names.should eq ["title", "body"]
    end
  end

  describe "#parse" do
    it "returns the node set corresponding to the parsed template" do
      parser = Marten::Template::Parser.new(
        <<-TEMPLATE
          Hello World, {{ name }}!
          {% if var %}Foo Bar{% endif %}
          TEMPLATE
      )

      node_set = parser.parse

      node_set.should be_a Marten::Template::NodeSet
      node_set.to_a[0].should be_a Marten::Template::Node::Text
      node_set.to_a[1].should be_a Marten::Template::Node::Variable
      node_set.to_a[2].should be_a Marten::Template::Node::Text
      node_set.to_a[3].should be_a Marten::Template::Node::Tag
    end

    it "raises if an empty variable is detected" do
      parser = Marten::Template::Parser.new(
        <<-TEMPLATE
          Hello World, {{ }}!
          TEMPLATE
      )

      expect_raises(
        Marten::Template::Errors::InvalidSyntax,
        "Empty variable detected on line 1"
      ) do
        parser.parse
      end
    end

    it "raises if an empty tag is detected" do
      parser = Marten::Template::Parser.new(
        <<-TEMPLATE
          Hello World, {% %}!
          TEMPLATE
      )

      expect_raises(
        Marten::Template::Errors::InvalidSyntax,
        "Empty tag detected on line 1"
      ) do
        parser.parse
      end
    end

    it "raises if an end tag is expected" do
      parser = Marten::Template::Parser.new(
        <<-TEMPLATE
          Hello World!
          TEMPLATE
      )

      expect_raises(
        Marten::Template::Errors::InvalidSyntax,
        "Unclosed tags, expected: endif, else, elsif"
      ) do
        parser.parse(up_to: ["endif", "else", "elsif"])
      end
    end

    it "properly decorates invalid syntax errors when in debug mode" do
      with_overridden_setting(:debug, true) do
        source = <<-TEMPLATE
          Hello World, {% %}!
          TEMPLATE

        parser = Marten::Template::Parser.new(source)

        error = expect_raises(
          Marten::Template::Errors::InvalidSyntax,
          "Empty tag detected on line 1"
        ) do
          parser.parse
        end

        error.source.should eq source
        error.token.not_nil!.type.should eq Marten::Template::Parser::TokenType::TAG
      end
    end

    it "does not decorate invalid syntax errors when not in debug mode" do
      parser = Marten::Template::Parser.new(
        <<-TEMPLATE
          Hello World, {% %}!
          TEMPLATE
      )

      error = expect_raises(
        Marten::Template::Errors::InvalidSyntax,
        "Empty tag detected on line 1"
      ) do
        parser.parse
      end

      error.source.should be_nil
      error.token.should be_nil
    end

    context "with whitespace control" do
      it "strips trailing whitespace from text preceding a left-trimmed variable" do
        parser = Marten::Template::Parser.new("Hello   {{- name }}")
        parser.parse.render(Marten::Template::Context{"name" => "John"}).should eq "HelloJohn"
      end

      it "strips leading whitespace from text following a right-trimmed variable" do
        parser = Marten::Template::Parser.new("Hello {{ name -}}   World")
        parser.parse.render(Marten::Template::Context{"name" => "John"}).should eq "Hello JohnWorld"
      end

      it "strips whitespace around comments when whitespace control is used" do
        parser = Marten::Template::Parser.new("Hello   {#- comment -#}   World")
        parser.parse.render(Marten::Template::Context.new).should eq "HelloWorld"
      end

      it "strips whitespace around tags when whitespace control is used" do
        parser = Marten::Template::Parser.new("  {%- assign x = 1 -%}  Done")
        parser.parse.render(Marten::Template::Context.new).should eq "Done"
      end

      it "strips whitespace inside block tags when whitespace control is used" do
        parser = Marten::Template::Parser.new(
          <<-TEMPLATE
            {%- if condition -%}
              Content
            {%- endif -%}
            After
            TEMPLATE
        )

        parser.parse.render(Marten::Template::Context{"condition" => true}).should eq "ContentAfter"
      end

      it "strips trailing whitespace from text preceding a left-trimmed block-ending tag" do
        parser = Marten::Template::Parser.new("Inner  {%- endif %}")

        nodes = parser.parse(up_to: ["endif"])
        nodes.render(Marten::Template::Context.new).should eq "Inner"
      end

      it "strips whitespace around multi-line comments, variables, and tags" do
        parser = Marten::Template::Parser.new(
          "Hello   {#-\n  first line\n  second line\n-#}   {{-\n  name\n-}}   {%-\n  if show\n-%}   !{%- endif %}"
        )
        parser.parse.render(Marten::Template::Context{"name" => "John", "show" => true}).should eq "HelloJohn!"
      end
    end

    context "with multi-line delimiters" do
      it "reports accurate line numbers in invalid syntax errors after multi-line tokens" do
        with_overridden_setting(:debug, true) do
          source = <<-TEMPLATE
            {# line 1
            line 2
            line 3 #}
            {% %}
            TEMPLATE

          parser = Marten::Template::Parser.new(source)

          error = expect_raises(
            Marten::Template::Errors::InvalidSyntax,
            "Empty tag detected on line 4"
          ) do
            parser.parse
          end

          error.token.not_nil!.line_number.should eq 4
        end
      end

      it "reports the opening line number for a multi-line empty variable or tag" do
        parser_1 = Marten::Template::Parser.new("Hello\n{{\n}}")
        expect_raises(
          Marten::Template::Errors::InvalidSyntax,
          "Empty variable detected on line 2"
        ) do
          parser_1.parse
        end

        parser_2 = Marten::Template::Parser.new("Hello\n{%\n%}")
        expect_raises(
          Marten::Template::Errors::InvalidSyntax,
          "Empty tag detected on line 2"
        ) do
          parser_2.parse
        end
      end
    end
  end

  describe "#apply_block_end_trim" do
    it "sets pending left trim for subsequent text nodes" do
      parser = Marten::Template::Parser.new("  After")
      token = Marten::Template::Parser::Token.new(
        Marten::Template::Parser::TokenType::TAG, "endif", 1, trim_right: true
      )

      parser.apply_block_end_trim(token)
      parser.parse.render(Marten::Template::Context.new).should eq "After"
    end
  end

  describe "#shift_token" do
    it "allows to explicitly shift tokens" do
      parser = Marten::Template::Parser.new("{{ prefix }} Hello World, {{ var }}!")

      shifted_token = parser.shift_token.not_nil!
      shifted_token.type.should eq Marten::Template::Parser::TokenType::VARIABLE
      shifted_token.content.should eq "prefix"

      node_set = parser.parse
      node_set.to_a[0].should be_a Marten::Template::Node::Text
      node_set.to_a[1].should be_a Marten::Template::Node::Variable
      node_set.to_a[2].should be_a Marten::Template::Node::Text
    end
  end
end
