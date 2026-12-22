require "./spec_helper"

describe Marten::HTTP::SSE::Event do
  describe "::new" do
    it "allows to initialize an event from data and optional fields" do
      event = Marten::HTTP::SSE::Event.new(data: "hello", id: "1", name: "notification", retry: 3000)

      event.data.should eq "hello"
      event.id.should eq "1"
      event.name.should eq "notification"
      event.retry.should eq 3000
    end

    it "sets optional fields to nil by default" do
      event = Marten::HTTP::SSE::Event.new(data: "hello")

      event.id.should be_nil
      event.name.should be_nil
      event.retry.should be_nil
    end

    it "raises when the id contains a newline" do
      expect_raises(Marten::HTTP::Errors::InvalidField) do
        Marten::HTTP::SSE::Event.new(data: "hello", id: "1\nevent: injected")
      end
    end

    it "raises when the name contains a carriage return" do
      expect_raises(Marten::HTTP::Errors::InvalidField) do
        Marten::HTTP::SSE::Event.new(data: "hello", name: "bad\rname")
      end
    end

    it "raises when the id contains a null character" do
      expect_raises(Marten::HTTP::Errors::InvalidField) do
        Marten::HTTP::SSE::Event.new(data: "hello", id: "1\u0000")
      end
    end

    it "allows a retry value of zero" do
      event = Marten::HTTP::SSE::Event.new(data: "hello", retry: 0)

      event.retry.should eq 0
    end

    it "raises when the retry value is negative" do
      expect_raises(Marten::HTTP::Errors::InvalidField) do
        Marten::HTTP::SSE::Event.new(data: "hello", retry: -1)
      end
    end
  end
end
