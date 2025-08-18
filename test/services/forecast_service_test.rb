require "test_helper"

class ForecastServiceTest < ActiveSupport::TestCase
  test "fetch parses open-mateo response" do
    body = {
      current: { temperature_2m: 21.5, time: "2025-08-15T10:00" },
      daily: {
        time: [ "2025-08-15", "2025-08-16" ],
        temperature_2m_max: [ 25.1, 24.0 ],
        temperature_2m_min: [ 16.3, 15.2 ]
      }
    }.to_json

    stub_request(:get, "https://api.open-meteo.com/v1/forecast")
      .with(query: hash_including(
        {
          "latitude" => "49.28",
          "longitude" => "-123.12",
          "current" => "temperature_2m",
          "daily" => "temperature_2m_max,temperature_2m_min",
          "timezone" => "auto"
        }
      ))
      .to_return(status: 200, body: body, headers: { "Content-Type"=>"application/json" })

    out = ForecastService.fetch(lat: 49.28, lon: -123.12)
    assert_equal 21.5, out[:current_c]
    assert_equal 25.1, out[:today_high_c]
    assert_equal 16.3, out[:today_low_c]
    assert_equal 2, out[:daily].size
  end
end
