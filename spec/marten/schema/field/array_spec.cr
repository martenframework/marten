require "./spec_helper"

describe Marten::Schema::Field::Array do
  describe "#empty_value?" do
    it "returns true if the value is nil" do
      field = Marten::Schema::Field::Array.new("test_field", Marten::Schema::Field::String.new("test_field"))
      field.empty_value?(nil).should be_true
    end

    it "returns true if the value is an empty array" do
      field = Marten::Schema::Field::Array.new("test_field", Marten::Schema::Field::String.new("test_field"))
      field.empty_value?([] of String).should be_true
    end

    it "returns false if the value is an array with at least one element" do
      field = Marten::Schema::Field::Array.new("test_field", Marten::Schema::Field::String.new("test_field"))
      field.empty_value?(["hello"]).should be_false
    end
  end

  describe "#deserialize" do
    it "returns an array of the deserialized values" do
      field = Marten::Schema::Field::Array.new("test_field", Marten::Schema::Field::String.new("test_field"))
      field.deserialize(["hello", "world"]).should eq ["hello", "world"]
    end

    it "returns nil if the value is nil" do
      field = Marten::Schema::Field::Array.new("test_field", Marten::Schema::Field::String.new("test_field"))
      field.deserialize(nil).should be_nil
    end

    it "returns an empty array if the value is an empty array" do
      field = Marten::Schema::Field::Array.new("test_field", Marten::Schema::Field::String.new("test_field"))
      field.deserialize([] of String).should eq [] of String
    end

    it "returns nil if the value is a JSON null" do
      field = Marten::Schema::Field::Array.new("test_field", Marten::Schema::Field::String.new("test_field"))
      field.deserialize(JSON.parse("null")).should be_nil
    end

    it "raises if the value is not an array" do
      field = Marten::Schema::Field::Array.new("test_field", Marten::Schema::Field::String.new("test_field"))
      expect_raises(Marten::Schema::Errors::UnexpectedFieldValue) { field.deserialize(42) }
    end

    it "raises if an array member is null" do
      field = Marten::Schema::Field::Array.new("test_field", Marten::Schema::Field::String.new("test_field"))
      expect_raises(Marten::Schema::Errors::UnexpectedFieldValue) { field.deserialize([JSON.parse("null")]) }
    end
  end

  describe "#get_raw_data" do
    it "returns the expected raw data based on the provided HTTP data object" do
      schema = Marten::Schema::Field::ArraySpec::TestSchema.new(
        Marten::HTTP::Params::Data{"test_field" => ["hello", "world"]}
      )

      field_1 = Marten::Schema::Field::Array.new("test_field", Marten::Schema::Field::String.new("test_field"))
      field_1.get_raw_data(schema.data).should eq ["hello", "world"]

      field_2 = Marten::Schema::Field::Array.new("other_field", Marten::Schema::Field::String.new("other_field"))
      field_2.get_raw_data(schema.data).should be_nil
    end

    it "returns the expected raw data based on the provided data hash object" do
      schema = Marten::Schema::Field::ArraySpec::TestSchema.new(
        Marten::Schema::DataHash{"test_field" => ["hello", "world"], "other_field" => "foo"}
      )

      field_1 = Marten::Schema::Field::Array.new("test_field", Marten::Schema::Field::String.new("test_field"))
      field_1.get_raw_data(schema.data).should eq ["hello", "world"]

      field_2 = Marten::Schema::Field::Array.new("other_field", Marten::Schema::Field::String.new("other_field"))
      field_2.get_raw_data(schema.data).should eq ["foo"]
    end

    it "returns the expected raw data if the values were extracted from a parsed JSON" do
      schema = Marten::Schema::Field::ArraySpec::TestSchema.new(
        Marten::HTTP::Params::Data{
          "test_field"  => [JSON.parse(%(["hello", "world"]))],
          "other_field" => [JSON.parse(%(["foo"]))],
        }
      )
      field = Marten::Schema::Field::Array.new("test_field", Marten::Schema::Field::String.new("test_field"))

      field.get_raw_data(schema.data).should eq ["hello", "world"]

      schema.valid?.should be_true

      schema.test_field.should eq ["hello", "world"]
    end

    it "returns JSON array members without converting them to strings" do
      data = Marten::HTTP::Params::Data{"ids" => [JSON.parse(%([1, 2, 3]))]}
      field = Marten::Schema::Field::Array.new("ids", Marten::Schema::Field::Int.new("ids"))

      field.get_raw_data(data).should eq JSON.parse(%([1, 2, 3])).as_a
    end

    it "returns nil if the JSON value is null" do
      data = Marten::HTTP::Params::Data{"ids" => [JSON.parse("null")]}
      field = Marten::Schema::Field::Array.new("ids", Marten::Schema::Field::Int.new("ids"))

      field.get_raw_data(data).should be_nil
    end

    it "returns the JSON value if it is not an array" do
      data = Marten::HTTP::Params::Data{"ids" => [JSON.parse(%({"a": 1}))]}
      field = Marten::Schema::Field::Array.new("ids", Marten::Schema::Field::Int.new("ids"))

      field.get_raw_data(data).should eq JSON.parse(%({"a": 1}))
    end
  end

  describe "#serialize" do
    it "returns the serialized values" do
      field = Marten::Schema::Field::Array.new("test_field", Marten::Schema::Field::String.new("test_field"))
      field.serialize(["hello", "world"]).should eq ["hello", "world"]
    end

    it "returns nil if the value is nil" do
      field = Marten::Schema::Field::Array.new("test_field", Marten::Schema::Field::String.new("test_field"))
      field.serialize(nil).should be_nil
    end

    it "returns nil if the value is not an array" do
      field = Marten::Schema::Field::Array.new("test_field", Marten::Schema::Field::String.new("test_field"))
      field.serialize(42).should be_nil
    end
  end

  describe "#validate" do
    it "validates the array values according to the provided field definition" do
      schema_1 = Marten::Schema::Field::ArraySpec::TestSchema.new(
        Marten::HTTP::Params::Data{"test_field" => ["hello", "world", "too_long"]}
      )
      schema_2 = Marten::Schema::Field::ArraySpec::TestSchema.new(
        Marten::HTTP::Params::Data{"test_field" => ["hello", "world"]}
      )

      field = Marten::Schema::Field::Array.new(
        "test_field",
        Marten::Schema::Field::String.new("test_field", max_size: 5)
      )

      field.perform_validation(schema_1)
      schema_1.errors.size.should eq 1
      schema_1.errors.first.field.should eq "test_field"
      schema_1.errors.first.message.should eq I18n.t("marten.schema.field.string.errors.too_long", max_size: 5)

      field.perform_validation(schema_2)
      schema_2.errors.should be_empty
    end

    it "validates JSON arrays of integers" do
      schema = Marten::Schema::Field::ArraySpec::IntSchema.new(
        Marten::HTTP::Params::Data{"ids" => [JSON.parse(%([1, 2, 3]))]}
      )

      schema.valid?.should be_true
      schema.ids.should eq [1, 2, 3]
    end

    it "validates JSON arrays of booleans" do
      schema = Marten::Schema::Field::ArraySpec::BoolSchema.new(
        Marten::HTTP::Params::Data{"flags" => [JSON.parse(%([true, false]))]}
      )

      schema.valid?.should be_true
      schema.flags.should eq [true, false]
    end

    it "validates JSON arrays of JSON objects" do
      schema = Marten::Schema::Field::ArraySpec::JSONSchema.new(
        Marten::HTTP::Params::Data{"items" => [JSON.parse(%([{"name": "a"}, {"name": "b"}]))]}
      )

      schema.valid?.should be_true
      schema.items.should eq [JSON.parse(%({"name": "a"})), JSON.parse(%({"name": "b"}))]
    end

    it "adds an error when a JSON array member is invalid for the member field" do
      schema = Marten::Schema::Field::ArraySpec::IntSchema.new(
        Marten::HTTP::Params::Data{"ids" => [JSON.parse(%([1, "x"]))]}
      )

      schema.valid?.should be_false
      schema.errors.first.field.should eq "ids"
      schema.errors.first.type.should eq "invalid"
    end

    it "adds an error when a JSON string array member is an object" do
      schema = Marten::Schema::Field::ArraySpec::TestSchema.new(
        Marten::HTTP::Params::Data{"test_field" => [JSON.parse(%([{"x": 1}]))]}
      )

      schema.valid?.should be_false
      schema.errors.first.field.should eq "test_field"
      schema.errors.first.type.should eq "invalid"
    end

    it "validates form arrays of integer strings" do
      schema = Marten::Schema::Field::ArraySpec::IntSchema.new(
        Marten::HTTP::Params::Data{"ids" => ["1", "2"]}
      )

      schema.valid?.should be_true
      schema.ids.should eq [1, 2]
    end

    it "adds a required error when a required JSON array value is null" do
      schema = Marten::Schema::Field::ArraySpec::IntSchema.new(
        Marten::HTTP::Params::Data{"ids" => [JSON.parse("null")]}
      )

      schema.valid?.should be_false
      schema.errors.first.field.should eq "ids"
      schema.errors.first.type.should eq "required"
    end

    it "treats a JSON null value as empty for optional array fields" do
      schema = Marten::Schema::Field::ArraySpec::TestSchema.new(
        Marten::HTTP::Params::Data{
          "test_field"  => [JSON.parse(%(["hello"]))],
          "other_field" => [JSON.parse("null")],
        }
      )

      schema.valid?.should be_true
      schema.other_field.should be_nil
    end

    it "adds an error when a JSON array value is not an array" do
      schema = Marten::Schema::Field::ArraySpec::IntSchema.new(
        Marten::HTTP::Params::Data{"ids" => [JSON.parse(%({"a": 1}))]}
      )

      schema.valid?.should be_false
      schema.errors.first.field.should eq "ids"
      schema.errors.first.type.should eq "invalid"
    end

    it "adds an error when a JSON array value is a string" do
      schema = Marten::Schema::Field::ArraySpec::TestSchema.new(
        Marten::HTTP::Params::Data{"test_field" => [JSON.parse(%("foo"))]}
      )

      schema.valid?.should be_false
      schema.errors.first.field.should eq "test_field"
      schema.errors.first.type.should eq "invalid"
    end

    it "adds an error when a JSON array member is null" do
      schema = Marten::Schema::Field::ArraySpec::IntSchema.new(
        Marten::HTTP::Params::Data{"ids" => [JSON.parse(%([1, null]))]}
      )

      schema.valid?.should be_false
      schema.errors.first.field.should eq "ids"
      schema.errors.first.type.should eq "invalid"
    end
  end

  describe "::contribute_to_schema" do
    it "sets up the expected getter method allowing to fetch type-safe validated field data" do
      schema = Marten::Schema::Field::ArraySpec::TestSchema.new(
        Marten::HTTP::Params::Data{"test_field" => ["red", "blue"]}
      )

      schema.test_field.should be_nil
      expect_raises(NilAssertionError) { schema.test_field! }
      schema.test_field?.should be_false

      schema.other_field.should be_nil
      expect_raises(NilAssertionError) { schema.other_field! }
      schema.other_field?.should be_false

      schema.valid?.should be_true

      schema.test_field.should eq ["red", "blue"]
      schema.test_field!.should eq ["red", "blue"]
      schema.test_field?.should be_true
      typeof(schema.test_field).should eq ::Array(String?)?

      schema.other_field.should be_nil
      expect_raises(NilAssertionError) { schema.other_field! }
      schema.other_field?.should be_false
      typeof(schema.other_field).should eq ::Array(String?)?
    end
  end
end

module Marten::Schema::Field::ArraySpec
  class TestSchema < Marten::Schema
    field :test_field, :array, of: :string
    field :other_field, :array, of: :string, required: false
    field :again_another_field, :array, of: :string, required: false, max_size: 5
  end

  class IntSchema < Marten::Schema
    field :ids, :array, of: :int
  end

  class BoolSchema < Marten::Schema
    field :flags, :array, of: :bool
  end

  class JSONSchema < Marten::Schema
    field :items, :array, of: :json
  end
end
