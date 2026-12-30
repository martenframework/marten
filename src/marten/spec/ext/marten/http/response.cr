class Marten::HTTP::Response
  # Parses the response content as JSON and returns the resulting `JSON::Any` object.
  def json : JSON::Any
    JSON.parse(content)
  end
end
