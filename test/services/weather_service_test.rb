require "test_helper"

class WeatherServiceTest < ActiveSupport::TestCase
  test "uses cache by zip for 30 min" do
    geo = { lat: 49.28, lon: -123.12, zip: "V6B 2W1", city: "Vancouver", state: "BC", country: "Canada" }

    GeocodingService.stub :lookup, geo do
      ForecastService.stub :fetch, { current_c: 20, today_high_c: 23, today_low_c: 15, daily: [] } do
        Rails.cache.clear

        result_one = WeatherService.for_address("addr")
        refute result_one.from_cache

        result_two = WeatherService.for_address("addr")
        assert result_two.from_cache
        assert_equal 20, result_two.forecast[:current_c]
      end
    end
  end
end
