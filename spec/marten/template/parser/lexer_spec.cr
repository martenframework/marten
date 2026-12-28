require "./spec_helper"

describe Marten::Template::Parser::Lexer do
  describe "#tokenize" do
    it "returns an empty array for an empty template" do
      lexer = Marten::Template::Parser::Lexer.new("")
      lexer.tokenize.should be_empty
    end

    it "is able to extract text tokens" do
      lexer = Marten::Template::Parser::Lexer.new(
        <<-TEMPLATE
          {% for user in users %}
          Hello {{ user.name }}
          {% endfor %}
          Bye!
          TEMPLATE
      )
      tokens = lexer.tokenize

      tokens[1].type.text?.should be_true
      tokens[1].content.should eq "\nHello "
      tokens[1].line_number.should eq 1

      tokens[3].type.text?.should be_true
      tokens[3].content.should eq "\n"
      tokens[3].line_number.should eq 2

      tokens[5].type.text?.should be_true
      tokens[5].content.should eq "\nBye!"
      tokens[5].line_number.should eq 3
    end

    it "is able to extract tag tokens" do
      lexer = Marten::Template::Parser::Lexer.new(
        <<-TEMPLATE
          {% for user in users %}
          Hello {{ user.name }}
          {% endfor %}
          Bye!
          TEMPLATE
      )
      tokens = lexer.tokenize

      tokens[0].type.tag?.should be_true
      tokens[0].content.should eq "for user in users"
      tokens[0].line_number.should eq 1

      tokens[4].type.tag?.should be_true
      tokens[4].content.should eq "endfor"
      tokens[4].line_number.should eq 3
    end

    it "is able to extract variable tokens" do
      lexer = Marten::Template::Parser::Lexer.new(
        <<-TEMPLATE
          {% for user in users %}
          Hello {{ user.name }}
          {% endfor %}
          Bye!
          TEMPLATE
      )
      tokens = lexer.tokenize

      tokens[2].type.variable?.should be_true
      tokens[2].content.should eq "user.name"
      tokens[2].line_number.should eq 2
    end

    it "is able to extract comment tokens" do
      lexer = Marten::Template::Parser::Lexer.new(
        <<-TEMPLATE
          {% for user in users %}
          Hello {{ user.name }}
          {% endfor %}
          {# Did it work? #}
          Bye!
          TEMPLATE
      )
      tokens = lexer.tokenize

      tokens[6].type.comment?.should be_true
      tokens[6].content.should eq ""
      tokens[6].line_number.should eq 4
    end

    it "is able to extract whitespace control flags from tags" do
      lexer = Marten::Template::Parser::Lexer.new("{%- if answer == 42 -%}")
      tokens = lexer.tokenize

      tokens[0].type.tag?.should be_true
      tokens[0].content.should eq "if answer == 42"
      tokens[0].trim_left?.should be_true
      tokens[0].trim_right?.should be_true
    end

    it "is able to extract whitespace control flags from variables" do
      lexer = Marten::Template::Parser::Lexer.new("{{- username -}}")
      tokens = lexer.tokenize

      tokens[0].type.variable?.should be_true
      tokens[0].content.should eq "username"
      tokens[0].trim_left?.should be_true
      tokens[0].trim_right?.should be_true
    end

    it "is able to extract whitespace control flags from comments" do
      lexer = Marten::Template::Parser::Lexer.new("{#- A comment -#}")
      tokens = lexer.tokenize

      tokens[0].type.comment?.should be_true
      tokens[0].trim_left?.should be_true
      tokens[0].trim_right?.should be_true
    end

    it "is able to process ignored verbatim blocks as expected" do
      lexer = Marten::Template::Parser::Lexer.new(
        <<-TEMPLATE
          {% for user in users %}
          {% verbatim %}
          Hello {{ user.name }}
          {% endverbatim %}
          {% endfor %}
          {# Did it work? #}
          Bye!
          TEMPLATE
      )
      tokens = lexer.tokenize

      tokens[0].type.tag?.should be_true
      tokens[0].content.should eq "for user in users"
      tokens[0].line_number.should eq 1

      tokens[1].type.text?.should be_true
      tokens[1].content.should eq "\n"
      tokens[1].line_number.should eq 1

      tokens[2].type.tag?.should be_true
      tokens[2].content.should eq "verbatim"
      tokens[2].line_number.should eq 2

      tokens[3].type.text?.should be_true
      tokens[3].content.should eq "\nHello "
      tokens[3].line_number.should eq 2

      tokens[4].type.text?.should be_true
      tokens[4].content.should eq "{{ user.name }}"
      tokens[4].line_number.should eq 3

      tokens[5].type.text?.should be_true
      tokens[5].content.should eq "\n"
      tokens[5].line_number.should eq 3

      tokens[6].type.tag?.should be_true
      tokens[6].content.should eq "endverbatim"
      tokens[6].line_number.should eq 4

      tokens[7].type.text?.should be_true
      tokens[7].content.should eq "\n"
      tokens[7].line_number.should eq 4

      tokens[8].type.tag?.should be_true
      tokens[8].content.should eq "endfor"
      tokens[8].line_number.should eq 5

      tokens[9].type.text?.should be_true
      tokens[9].content.should eq "\n"
      tokens[9].line_number.should eq 5

      tokens[10].type.comment?.should be_true
      tokens[10].content.should eq ""
      tokens[10].line_number.should eq 6

      tokens[11].type.text?.should be_true
      tokens[11].content.should eq "\nBye!"
      tokens[11].line_number.should eq 6
    end

    it "tokenizes a variable whose string literal contains the variable end delimiter" do
      lexer = Marten::Template::Parser::Lexer.new(%({{ "}}" }}))
      tokens = lexer.tokenize

      tokens.size.should eq 1
      tokens[0].type.variable?.should be_true
      tokens[0].content.should eq %q("}}")
    end

    it "tokenizes a tag whose string literal contains the tag end delimiter" do
      lexer = Marten::Template::Parser::Lexer.new(%({% assign x = "%}" %}))
      tokens = lexer.tokenize

      tokens.size.should eq 1
      tokens[0].type.tag?.should be_true
      tokens[0].content.should eq %(assign x = "%}")
    end

    it "tokenizes a tag whose single-quoted string contains the tag end delimiter" do
      lexer = Marten::Template::Parser::Lexer.new(%({% assign x = '%}' %}))
      tokens = lexer.tokenize

      tokens.size.should eq 1
      tokens[0].type.tag?.should be_true
      tokens[0].content.should eq %(assign x = '%}')
    end

    it "tokenizes a variable whose escaped quote precedes the variable end delimiter" do
      lexer = Marten::Template::Parser::Lexer.new(%({{ "foo \\"}}" }}))
      tokens = lexer.tokenize

      tokens.size.should eq 1
      tokens[0].type.variable?.should be_true
      tokens[0].content.should eq %("foo \\"}}")
    end

    it "tokenizes a comment whose string literal contains the comment end delimiter" do
      [%({# say "#}" #}), %({#\n  say "#}"\n#}), %q({# say "foo \#} bar" #})].each do |template|
        tokens = Marten::Template::Parser::Lexer.new(template).tokenize

        tokens.size.should eq 1
        tokens[0].type.comment?.should be_true
      end
    end

    it "tokenizes multi-line variables and tags whose string literals contain end delimiters" do
      var_tokens = Marten::Template::Parser::Lexer.new(%({{ "line 1\n}}" }})).tokenize
      var_tokens.size.should eq 1
      var_tokens[0].type.variable?.should be_true
      var_tokens[0].content.should eq %("line 1\n}}")

      tag_tokens = Marten::Template::Parser::Lexer.new(%({% assign x = "line 1\n%}" %})).tokenize
      tag_tokens.size.should eq 1
      tag_tokens[0].type.tag?.should be_true
      tag_tokens[0].content.should eq %(assign x = "line 1\n%}")
    end

    it "tokenizes comments containing unmatched apostrophes without swallowing following lines" do
      lexer = Marten::Template::Parser::Lexer.new(
        <<-TEMPLATE
          {#
            Don't remove this wrapper
          #}
          <p>It's important</p>
          {# end #}
          TEMPLATE
      )
      tokens = lexer.tokenize

      tokens.size.should eq 3
      tokens[0].type.comment?.should be_true
      tokens[0].line_number.should eq 1
      tokens[1].type.text?.should be_true
      tokens[1].content.should eq "\n<p>It's important</p>\n"
      tokens[1].line_number.should eq 3
      tokens[2].type.comment?.should be_true
      tokens[2].line_number.should eq 5
    end

    it "does not pair quotes inside a comment with quotes outside of it" do
      {
        "{# Don't remove #} It's important\n{# end #}"     => " It's important\n",
        "{# it's #} a {# b's #}"                           => " a ",
        %({# 5" wide #}<div class="box">hi</div>)          => %(<div class="box">hi</div>),
        %({# 5" wide #}<div class="box">hi</div>{# end #}) => %(<div class="box">hi</div>),
        "{# '90s style #}<p>hi</p>"                        => "<p>hi</p>",
        "{# '90s style #}<p>hi</p>\n{# end #}"             => "<p>hi</p>\n",
        "{# '90s style #}<p>hi</p>{# It's the end #}"      => "<p>hi</p>",
        %({# "hello!" #}<p>hi</p>{# "world" #})            => "<p>hi</p>",
        %({# "" #}<p>hi</p>{# "world" #})                  => "<p>hi</p>",
      }.each do |template, text|
        tokens = Marten::Template::Parser::Lexer.new(template).tokenize

        tokens[0].type.comment?.should be_true
        tokens[1].type.text?.should be_true
        tokens[1].content.should eq text
      end
    end

    it "tokenizes a comment that contains an endverbatim tag" do
      [
        "{# Wrap examples in {% verbatim %} and {% endverbatim %} #}",
        %({# "{% endverbatim %}" #}),
        "{# {%- endverbatim %} #}",
      ].each do |template|
        tokens = Marten::Template::Parser::Lexer.new(template).tokenize

        tokens.size.should eq 1
        tokens[0].type.comment?.should be_true
      end
    end

    it "does not let stray delimiters or comment strings swallow the end tag of a verbatim block" do
      [
        "A stray {%\n{% endverbatim %}",
        "A stray {{\n{% endverbatim %}",
        "A stray {#\n{% endverbatim %} {# later #}",
        %({# "a!" #} {% endverbatim %} {# "end" #}),
        "{# '90s #} {% endverbatim %} {# it's #}",
        %({# " #} {% endverbatim %}" #}),
      ].each do |body|
        tokens = Marten::Template::Parser::Lexer.new("{% verbatim %}\n#{body}\n{{ after }}").tokenize

        tokens.count { |t| t.type.tag? && t.content == "endverbatim" }.should eq 1
        tokens.last.type.variable?.should be_true
        tokens.last.content.should eq "after"
      end
    end

    it "tokenizes very long tokens and stray delimiters in large templates" do
      tokens = Marten::Template::Parser::Lexer.new("{# #{"a" * 70_000} #}{% #{"a" * 70_000} %}").tokenize
      tokens.size.should eq 2
      tokens[0].type.comment?.should be_true
      tokens[1].type.tag?.should be_true

      tokens = Marten::Template::Parser::Lexer.new("{# stray\n#{"<p>hello</p>\n" * 6_000}{# end #}").tokenize
      tokens.size.should eq 1
      tokens[0].type.comment?.should be_true
    end

    it "is able to extract multi-line comments, variables, and tags with accurate line numbers" do
      lexer = Marten::Template::Parser::Lexer.new(
        <<-TEMPLATE
          {# First line
          second line #}
          {% if
            foo &&
            bar %}
          {{
            user.name |
            upcase
          }}
          {% endif %}
          TEMPLATE
      )
      tokens = lexer.tokenize

      tokens[0].type.comment?.should be_true
      tokens[0].content.should eq ""
      tokens[0].line_number.should eq 1

      tokens[1].type.text?.should be_true
      tokens[1].content.should eq "\n"
      tokens[1].line_number.should eq 2

      tokens[2].type.tag?.should be_true
      tokens[2].content.should eq "if\n  foo &&\n  bar"
      tokens[2].line_number.should eq 3

      tokens[3].type.text?.should be_true
      tokens[3].content.should eq "\n"
      tokens[3].line_number.should eq 5

      tokens[4].type.variable?.should be_true
      tokens[4].content.should eq "user.name |\n  upcase"
      tokens[4].line_number.should eq 6

      tokens[5].type.text?.should be_true
      tokens[5].content.should eq "\n"
      tokens[5].line_number.should eq 9

      tokens[6].type.tag?.should be_true
      tokens[6].content.should eq "endif"
      tokens[6].line_number.should eq 10
    end

    it "is able to extract whitespace control flags from multi-line tokens" do
      lexer = Marten::Template::Parser::Lexer.new(
        "{#-\n  multi-line\n  comment\n-#}{{- \n  username\n-}}{%-\n  if true\n-%}"
      )
      tokens = lexer.tokenize

      tokens[0].type.comment?.should be_true
      tokens[0].trim_left?.should be_true
      tokens[0].trim_right?.should be_true
      tokens[0].line_number.should eq 1

      tokens[1].type.variable?.should be_true
      tokens[1].content.should eq "username"
      tokens[1].trim_left?.should be_true
      tokens[1].trim_right?.should be_true
      tokens[1].line_number.should eq 4

      tokens[2].type.tag?.should be_true
      tokens[2].content.should eq "if true"
      tokens[2].trim_left?.should be_true
      tokens[2].trim_right?.should be_true
      tokens[2].line_number.should eq 6
    end

    it "ignores template syntax inside a multi-line comment" do
      lexer = Marten::Template::Parser::Lexer.new(
        <<-TEMPLATE
          a{# comment with
          {{ ignored_var }} and {% if ignored %}
          end #}b
          TEMPLATE
      )
      tokens = lexer.tokenize

      tokens.size.should eq 3
      tokens[0].type.text?.should be_true
      tokens[0].content.should eq "a"
      tokens[1].type.comment?.should be_true
      tokens[1].line_number.should eq 1
      tokens[2].type.text?.should be_true
      tokens[2].content.should eq "b"
      tokens[2].line_number.should eq 3
    end

    it "handles an unclosed comment delimiter across lines up to the next closing delimiter" do
      lexer = Marten::Template::Parser::Lexer.new("a{# stray\nhello {# closed #}b")
      tokens = lexer.tokenize

      tokens.size.should eq 3
      tokens[0].type.text?.should be_true
      tokens[0].content.should eq "a"
      tokens[1].type.comment?.should be_true
      tokens[1].line_number.should eq 1
      tokens[2].type.text?.should be_true
      tokens[2].content.should eq "b"
      tokens[2].line_number.should eq 2
    end

    it "keeps an unclosed delimiter without a closing delimiter as raw text" do
      lexer = Marten::Template::Parser::Lexer.new("a{# unclosed\nsecond line")
      tokens = lexer.tokenize

      tokens.size.should eq 1
      tokens[0].type.text?.should be_true
      tokens[0].content.should eq "a{# unclosed\nsecond line"
      tokens[0].line_number.should eq 1
    end

    it "preserves multi-line constructs inside verbatim blocks as raw text with accurate line numbers" do
      lexer = Marten::Template::Parser::Lexer.new(
        <<-TEMPLATE
          {% verbatim %}
          {{ foo
          bar }}
          {# line 1
          line 2 #}
          {% if a
          %}
          {% endverbatim %}
          {{ after }}
          TEMPLATE
      )
      tokens = lexer.tokenize

      tokens[0].type.tag?.should be_true
      tokens[0].content.should eq "verbatim"
      tokens[0].line_number.should eq 1

      tokens[2].type.text?.should be_true
      tokens[2].content.should eq "{{ foo\nbar }}"
      tokens[2].line_number.should eq 2

      tokens[4].type.text?.should be_true
      tokens[4].content.should eq "{# line 1\nline 2 #}"
      tokens[4].line_number.should eq 4

      tokens[6].type.text?.should be_true
      tokens[6].content.should eq "{% if a\n%}"
      tokens[6].line_number.should eq 6

      tokens[8].type.tag?.should be_true
      tokens[8].content.should eq "endverbatim"
      tokens[8].line_number.should eq 8

      tokens[10].type.variable?.should be_true
      tokens[10].content.should eq "after"
      tokens[10].line_number.should eq 9
    end
  end
end
