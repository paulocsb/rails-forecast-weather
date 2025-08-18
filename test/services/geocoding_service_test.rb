require "test_helper"

class GeocodingServiceTest < ActiveSupport::TestCase
  test "lookup returns normalized fields" do
    mock = Minitest::Mock.new
    def mock.latitude; 49.2827; end
    def mock.longitude; -123.1207; end
    def mock.postal_code; "V6B 2W1"; end
    def mock.city; "Vancouver"; end
    def mock.state; "British Columbia"; end
    def mock.country; "Canada"; end
    def mock.data; { "address" => { "postcode" => "V6B 2W1" } }; end

    Geocoder.stub :search, [ mock ] do
      out = GeocodingService.lookup("700 Granville St, Vancouver")
      assert_equal "V6B 2W1", out[:zip]
      assert_in_delta 49.28, out[:lat], 0.1
    end
  end
end
