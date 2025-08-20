require "test_helper"

class ForecastsControllerTest < ActionDispatch::IntegrationTest
  test "renders results when q is present" do
    result = WeatherService::Result.new(
      success?: true,
      forecast: { current_c: 20, today_high_c: 23, today_low_c: 15, daily: [], observed_at: Time.now },
      from_cache: false,
      location: { city: "Vancouver", state: "BC", country: "Canada", zip: "V6B 2W1", lat: 49.28, lon: -123.12 }
    )

    WeatherService.stub :for_address, result do
      get root_path(q: "700 Granville St, Vancouver")
      assert_response :success
      assert_match "Vancouver", response.body
      assert_match "Current", response.body
    end
  end
end
