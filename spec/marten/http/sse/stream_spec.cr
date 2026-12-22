require "./spec_helper"

describe Marten::HTTP::SSE::Stream do
  describe "::new" do
    it "raises when the default name contains a newline" do
      expect_raises(Marten::HTTP::Errors::InvalidField) do
        Marten::HTTP::SSE::Stream.new(IO::Memory.new, default_name: "bad\nname")
      end
    end

    it "raises when the default retry value is negative" do
      expect_raises(Marten::HTTP::Errors::InvalidField) do
        Marten::HTTP::SSE::Stream.new(IO::Memory.new, default_retry: -1)
      end
    end
  end

  describe "#write" do
    it "writes a string data event to the IO" do
      io = IO::Memory.new
      stream = Marten::HTTP::SSE::Stream.new(io)

      stream.write("hello")

      io.to_s.should eq "data: hello\n\n"
    end

    it "serializes non-string data as JSON" do
      io = IO::Memory.new
      stream = Marten::HTTP::SSE::Stream.new(io)

      stream.write({message: "Hello"})

      io.to_s.should eq "data: {\"message\":\"Hello\"}\n\n"
    end

    it "applies default name and retry values" do
      io = IO::Memory.new
      stream = Marten::HTTP::SSE::Stream.new(io, default_name: "notification", default_retry: 3000)

      stream.write("hello", id: "1")

      io.to_s.should eq "id: 1\nevent: notification\nretry: 3000\ndata: hello\n\n"
    end

    it "allows overriding default name and retry values" do
      io = IO::Memory.new
      stream = Marten::HTTP::SSE::Stream.new(io, default_name: "notification", default_retry: 3000)

      stream.write("hello", name: "update", retry: 5000)

      io.to_s.should eq "event: update\nretry: 5000\ndata: hello\n\n"
    end

    it "allows setting retry to zero without falling back to the default" do
      io = IO::Memory.new
      stream = Marten::HTTP::SSE::Stream.new(io, default_retry: 3000)

      stream.write("hello", retry: 0)

      io.to_s.should eq "retry: 0\ndata: hello\n\n"
    end
  end

  describe "#write_event" do
    it "writes a fully constructed event" do
      io = IO::Memory.new
      stream = Marten::HTTP::SSE::Stream.new(io)

      stream.write_event(Marten::HTTP::SSE::Event.new(data: "hello", id: "1", name: "notification"))

      io.to_s.should eq "id: 1\nevent: notification\ndata: hello\n\n"
    end

    it "applies default name and retry when missing from the event" do
      io = IO::Memory.new
      stream = Marten::HTTP::SSE::Stream.new(io, default_name: "notification", default_retry: 3000)

      stream.write_event(Marten::HTTP::SSE::Event.new(data: "hello"))

      io.to_s.should eq "event: notification\nretry: 3000\ndata: hello\n\n"
    end
  end

  describe "#ping" do
    it "writes an empty SSE comment by default" do
      io = IO::Memory.new
      stream = Marten::HTTP::SSE::Stream.new(io)

      stream.ping

      io.to_s.should eq ":\n\n"
    end

    it "writes an SSE comment with content" do
      io = IO::Memory.new
      stream = Marten::HTTP::SSE::Stream.new(io)

      stream.ping("keepalive")

      io.to_s.should eq ": keepalive\n\n"
    end

    it "raises when the comment contains a newline" do
      stream = Marten::HTTP::SSE::Stream.new(IO::Memory.new)

      expect_raises(Marten::HTTP::Errors::InvalidField) do
        stream.ping("a\nb")
      end
    end
  end
end
