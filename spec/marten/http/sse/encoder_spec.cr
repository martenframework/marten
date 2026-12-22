require "./spec_helper"

describe Marten::HTTP::SSE::Encoder do
  describe "::encode" do
    it "encodes a simple data event" do
      event = Marten::HTTP::SSE::Event.new(data: "hello")

      Marten::HTTP::SSE::Encoder.encode(event).should eq "data: hello\n\n"
    end

    it "encodes all event fields" do
      event = Marten::HTTP::SSE::Event.new(data: "hello", id: "42", name: "notification", retry: 3000)

      Marten::HTTP::SSE::Encoder.encode(event).should eq(
        "id: 42\nevent: notification\nretry: 3000\ndata: hello\n\n"
      )
    end

    it "encodes multi-line data as successive data fields" do
      event = Marten::HTTP::SSE::Event.new(data: "hello\nworld")

      Marten::HTTP::SSE::Encoder.encode(event).should eq "data: hello\ndata: world\n\n"
    end

    it "encodes CR-only line breaks as successive data fields" do
      event = Marten::HTTP::SSE::Event.new(data: "hello\rworld")

      Marten::HTTP::SSE::Encoder.encode(event).should eq "data: hello\ndata: world\n\n"
    end

    it "encodes CRLF line breaks as successive data fields" do
      event = Marten::HTTP::SSE::Event.new(data: "hello\r\nworld")

      Marten::HTTP::SSE::Encoder.encode(event).should eq "data: hello\ndata: world\n\n"
    end

    it "encodes an empty data payload" do
      event = Marten::HTTP::SSE::Event.new(data: "")

      Marten::HTTP::SSE::Encoder.encode(event).should eq "data: \n\n"
    end

    it "preserves a trailing newline in the data payload" do
      event = Marten::HTTP::SSE::Event.new(data: "hello\n")

      Marten::HTTP::SSE::Encoder.encode(event).should eq "data: hello\ndata: \n\n"
    end
  end

  describe "::encode_comment" do
    it "encodes an empty comment by default" do
      Marten::HTTP::SSE::Encoder.encode_comment.should eq ":\n\n"
    end

    it "encodes a comment with content" do
      Marten::HTTP::SSE::Encoder.encode_comment("ping").should eq ": ping\n\n"
    end

    it "raises when the comment contains a newline" do
      expect_raises(Marten::HTTP::Errors::InvalidField) do
        Marten::HTTP::SSE::Encoder.encode_comment("a\nb")
      end
    end
  end
end
