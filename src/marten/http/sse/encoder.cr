module Marten
  module HTTP
    module SSE
      # Encodes Server-Sent Events according to the SSE wire format.
      #
      # See https://html.spec.whatwg.org/multipage/server-sent-events.html.
      module Encoder
        extend self

        # Encodes an `Event` into the SSE wire format.
        #
        # Multi-line data payloads are encoded as successive `data:` fields. Line breaks may be LF, CR, or CRLF. The
        # resulting string always ends with a blank line that delimits the event.
        def encode(event : Event) : String
          String.build do |io|
            io << "id: " << event.id << '\n' if event.id
            io << "event: " << event.name << '\n' if event.name
            io << "retry: " << event.retry << '\n' if event.retry

            data_lines(event.data).each do |line|
              io << "data: " << line << '\n'
            end

            io << '\n'
          end
        end

        # Encodes an SSE comment line, typically used as a keepalive ping.
        #
        # The comment must not contain NULL, LF, or CR characters.
        def encode_comment(comment : String = "") : String
          SSE.validate_field!("comment", comment) unless comment.empty?

          String.build do |io|
            io << ':'
            io << ' ' << comment unless comment.empty?
            io << '\n' << '\n'
          end
        end

        private def data_lines(data : String) : Array(String)
          return [""] if data.empty?

          lines = [] of String
          start = 0
          index = 0

          while index < data.size
            char = data[index]

            if char == '\r'
              lines << data[start...index]
              index += 1
              index += 1 if index < data.size && data[index] == '\n'
              start = index
            elsif char == '\n'
              lines << data[start...index]
              index += 1
              start = index
            else
              index += 1
            end
          end

          lines << data[start..]
          lines
        end
      end
    end
  end
end
