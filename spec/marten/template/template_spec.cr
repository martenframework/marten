require "./spec_helper"

describe Marten::Template::Template do
  describe "#nodes" do
    it "returns the nodes of the template" do
      template = Marten::Template::Template.new("{% if answer == 42 %}ok{% endif %}")
      template.nodes.should be_a Marten::Template::NodeSet
      template.nodes.size.should eq 1
      template.nodes.first.as(Marten::Template::Node::Tag).tag.should be_a Marten::Template::Tag::If
    end
  end

  describe "#render" do
    it "can render a template from without a context" do
      template = Marten::Template::Template.new("Hello!")
      template.render.should eq "Hello!"
    end

    it "can render a template from a given context" do
      template = Marten::Template::Template.new("{% if answer == 42 %}ok{% endif %}")
      template.render(Marten::Template::Context{"answer" => 42}).should eq "ok"
    end

    it "can render a template from a given context hash" do
      template = Marten::Template::Template.new("{% if answer == 42 %}ok{% endif %}")
      template.render({"answer" => 42}).should eq "ok"
    end

    it "can render a template from a given context named tuple" do
      template = Marten::Template::Template.new("{% if answer == 42 %}ok{% endif %}")
      template.render({answer: 42}).should eq "ok"
    end

    it "can render a template using whitespace control" do
      template = Marten::Template::Template.new(
        <<-TEMPLATE
          {%- if username == "John Doe" -%}
            Wow, {{ username -}} , you have a long name!
          {%- else -%}
            Hello there!
          {%- endif %}
          TEMPLATE
      )

      template.render(Marten::Template::Context{"username" => "John Doe"}).should eq(
        "Wow, John Doe, you have a long name!"
      )
      template.render(Marten::Template::Context{"username" => "Bob"}).should eq "Hello there!"
    end

    it "can render a template containing multi-line comments" do
      template = Marten::Template::Template.new("a{# first line\nsecond line #}b")
      template.render.should eq "ab"
    end

    it "can render a template containing multi-line variables" do
      template_1 = Marten::Template::Template.new("{{ 1\n }}")
      template_1.render.should eq "1"

      template_2 = Marten::Template::Template.new("{{ name\n| default:\n'stranger'\n| upcase }}")
      template_2.render({"name" => nil}).should eq "STRANGER"
      template_2.render({"name" => "alice"}).should eq "ALICE"
    end

    it "can render a template containing multi-line tags" do
      if_template = Marten::Template::Template.new(
        <<-TEMPLATE
          {% if
            a &&
            b
          %}both{% elsif
            a ||
            b
          %}one{% else %}none{% endif %}
          TEMPLATE
      )
      if_template.render({"a" => true, "b" => true}).should eq "both"
      if_template.render({"a" => true, "b" => false}).should eq "one"
      if_template.render({"a" => false, "b" => false}).should eq "none"

      for_template = Marten::Template::Template.new(
        "{% for\n  k,\n  v\n  in\n  pairs\n%}{{ k }}={{ v }};{% endfor %}"
      )
      for_template.render({"pairs" => {"a" => "1", "b" => "2"}}).should eq "a=1;b=2;"

      url_template = Marten::Template::Template.new(
        <<-TEMPLATE
          {% url
            "dummy_with_id_and_scope"
            id: 42,
            scope: "ns"
          %}
          TEMPLATE
      )
      url_template.render.should eq Marten.routes.reverse(:dummy_with_id_and_scope, id: 42, scope: "ns")

      include_template = Marten::Template::Template.new(
        <<-TEMPLATE
          {% include
            "partials/hello_world.html"
            with
              name = user_name,
              source = source_name
            isolated
          %}
          TEMPLATE
      )
      rendered = include_template.render({"user_name" => "FooBar", "source_name" => "test"})
      rendered.includes?("Hello World, FooBar!").should be_true
      rendered.includes?("From test!").should be_true

      with_template = Marten::Template::Template.new(
        <<-TEMPLATE
          {% with
            a = 1,
            b = 2
          %}{{ a }}-{{ b }}{% endwith %}
          TEMPLATE
      )
      with_template.render.should eq "1-2"

      assign_template = Marten::Template::Template.new(
        <<-TEMPLATE
          {% assign
            greeting = name | upcase
            unless defined
          %}{{ greeting }}
          TEMPLATE
      )
      assign_template.render({"name" => "hello"}).should eq "HELLO"
    end
  end
end
