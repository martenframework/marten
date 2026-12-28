module Marten
  module Template
    class Parser
      # The Marten template lexer.
      #
      # This class allows to perform a lexical analysis from a raw template: given a text input, the `#tokenize` method
      # converts a sequence of characters into an array of tokens that represents the ramifications of the considered
      # template (tags, variables, comments and raw text).
      class Lexer
        def initialize(@source : String)
        end

        # Processes the template source and returns an array of lexical tokens.
        def tokenize : Array(Token)
          # We scan the raw template for tags, variables, and comments, and keep the text between those structures.
          # Line numbers are tracked for debugging. Inside a `{% verbatim %}` block, template structures are kept as
          # raw text, except for the matching `{% endverbatim %}` tag, which must still be recognized when a stray
          # `{#`, `{%`, or `{{` would otherwise swallow it.
          tokens = [] of Token
          verbatim = false
          line_number = 1
          pos = 0

          while pos < @source.size
            if verbatim
              end_index = verbatim.is_a?(String) ? endverbatim_index(pos, verbatim) : nil
              match = TOKENIZER_RE.match(@source, pos)

              if match && (end_index.nil? || match.end <= end_index)
                line_number = emit_text(tokens, pos, match.begin, line_number)
                token, verbatim, line_number = process_raw_token(match[0], false, verbatim, line_number)
                tokens << token
                pos = match.end
              elsif end_index
                line_number = emit_text(tokens, pos, end_index, line_number)
                end_match = TAG_RE.match!(@source, end_index)
                token, verbatim, line_number = process_raw_token(end_match[0], false, verbatim, line_number)
                tokens << token
                pos = end_match.end
              else
                emit_text(tokens, pos, @source.size, line_number)
                break
              end
            else
              match = TOKENIZER_RE.match(@source, pos)

              unless match
                emit_text(tokens, pos, @source.size, line_number)
                break
              end

              line_number = emit_text(tokens, pos, match.begin, line_number)
              token, verbatim, line_number = process_raw_token(match[0], false, verbatim, line_number)
              tokens << token
              pos = match.end
            end
          end

          tokens
        end

        private TAG_START = "{%"
        private TAG_END   = "%}"

        private VARIABLE_START = "{{"
        private VARIABLE_END   = "}}"

        private COMMENT_START = "{#"
        private COMMENT_END   = "#}"

        # A `{` that does not start a comment.
        private COMMENT_STRING_BRACE_RE = /\{(?!\#)/

        # Ensures that the current comment closes before another comment starts.
        private COMMENT_CLOSES_RE = /(?=(?:[^{\#]++|#{COMMENT_STRING_BRACE_RE}|\#(?!\}))*+\#\})/

        # A closing delimiter ends a token only outside a quoted string, so `{{ "}}" }}` and
        # `{% assign x = "%}" %}` stay whole. Tags and variables may span lines but cannot contain an
        # unquoted opening delimiter: a stray `{%` or `{{` is kept as raw text instead of swallowing the
        # next token (such as `{% endverbatim %}`).
        #
        # In comments, a quote that is not preceded by a word character (so `Don't` and `5"` are prose)
        # opens a single-line string. A string containing `#}` is only kept when the comment still closes
        # after it (see `COMMENT_CLOSES_RE`); otherwise its quote is a plain character. Comment strings
        # never contain `{#` after a `#}`.
        #
        # Loops consume runs of characters and are possessive, which keeps matching linear and long
        # tokens from exhausting the PCRE2 JIT stack.
        private TAG_RE = /
          \{%-?
            (?:
              [^"'%{]++
              | "(?:[^"\\]++|\\.)*+"
              | '(?:[^'\\]++|\\.)*+'
              | %(?!\})
              | \{(?![%{\#])
            )*+
            -?
            %\}
        /x
        private TOKENIZER_RE = /
          (
            #{TAG_RE}
            |
            \{\{-?
              (?:
                [^"'}{]++
                | "(?:[^"\\]++|\\.)*+"
                | '(?:[^'\\]++|\\.)*+'
                | \}(?!\})
                | \{(?![%{\#])
              )*+
              -?
              \}\}
            |
            \{\#-?
              (?:
                [^"'\#{]++
                | (?<!\w)"
                  (?:[^"\\\#{\n]++|\\(?=\#\})|\\.|\#(?!\})|#{COMMENT_STRING_BRACE_RE})*+
                  (?:"|\#\}(?:[^"\\{\n]++|\\.|#{COMMENT_STRING_BRACE_RE})*+"#{COMMENT_CLOSES_RE})
                | (?<!\w)'
                  (?:[^'\\\#{\n]++|\\(?=\#\})|\\.|\#(?!\})|#{COMMENT_STRING_BRACE_RE})*+
                  (?:'|\#\}(?:[^'\\{\n]++|\\.|#{COMMENT_STRING_BRACE_RE})*+'#{COMMENT_CLOSES_RE})
                | ["']
                | \#(?!\})
                | \{
              )*+
              -?
              \#\}
          )
        /x

        private VERBATIM_TAG_NAME = "verbatim"

        private def emit_text(tokens, pos, finish, line_number)
          if finish > pos
            text = @source[pos...finish]
            tokens << Token.new(TokenType::TEXT, text, line_number)
            line_number += text.count('\n')
          end

          line_number
        end

        private def endverbatim_index(pos, verbatim) : Int32?
          search_from = pos

          while index = @source.index(TAG_START, search_from)
            if (match = TAG_RE.match(@source, index)) && match.begin == index
              content, _, _ = extract_delimited_content(match[0], TAG_START, TAG_END)
              return index if content.strip == verbatim

              search_from = match.end
            else
              search_from = index + TAG_START.size
            end
          end
        end

        private def process_raw_token(raw_token, is_text, verbatim, line_number)
          if !is_text && raw_token.starts_with?(TAG_START)
            block_content, _, _ = extract_delimited_content(raw_token, TAG_START, TAG_END)
            block_content = block_content.strip
            verbatim = false if verbatim.is_a?(String) && block_content == verbatim
          end

          token = if !is_text && !verbatim && raw_token.starts_with?(VARIABLE_START)
                    content, trim_left, trim_right =
                      extract_delimited_content(raw_token, VARIABLE_START, VARIABLE_END)
                    Token.new(TokenType::VARIABLE, content.strip, line_number, trim_left, trim_right)
                  elsif !is_text && !verbatim && raw_token.starts_with?(TAG_START)
                    block_content, trim_left, trim_right =
                      extract_delimited_content(raw_token, TAG_START, TAG_END)
                    block_content = block_content.strip
                    verbatim = "end#{block_content}" if block_content.starts_with?(VERBATIM_TAG_NAME)
                    Token.new(TokenType::TAG, block_content, line_number, trim_left, trim_right)
                  elsif !is_text && !verbatim && raw_token.starts_with?(COMMENT_START)
                    _, trim_left, trim_right =
                      extract_delimited_content(raw_token, COMMENT_START, COMMENT_END)
                    Token.new(TokenType::COMMENT, "", line_number, trim_left, trim_right)
                  else
                    Token.new(TokenType::TEXT, raw_token, line_number)
                  end

          line_number += raw_token.count('\n')

          {token, verbatim, line_number}
        end

        private def extract_delimited_content(raw_token, start, finish) : {String, Bool, Bool}
          trim_left = raw_token[start.size]? == '-'
          content_start = start.size + (trim_left ? 1 : 0)

          trim_right = raw_token[-(finish.size + 1)]? == '-'
          content_end = trim_right ? -(finish.size + 1) : -finish.size

          {raw_token[content_start...content_end], trim_left, trim_right}
        end
      end
    end
  end
end
