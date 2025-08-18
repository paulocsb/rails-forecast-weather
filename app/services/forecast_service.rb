require "json"

class ForecastService
  ENDPOINT = "https://api.open-meteo.com/v1/forecast".freeze

  def self.fetch(lat:, lon:)
    conn = Faraday.new(url: ENDPOINT) do |f|
      f.request :retry, max: 2, interval: 0.2, backoff_factor: 2
      f.options.timeout = 5
      f.options.open_timeout = 3
      f.adapter Faraday.default_adapter
    end

    params = {
      latitude: lat,
      longitude: lon,
      current: "temperature_2m",
      daily: "temperature_2m_max,temperature_2m_min",
      timezone: "auto"
    }

    resp = conn.get("", params)
    return nil unless resp.success?

    data = JSON.parse(resp.body)

    current_c = data.dig("current", "temperature_2m")
    observed_at = parse_time(data.dig("current", "time"))

    daily_dates = data.dig("daily", "time") || []
    highs = data.dig("daily", "temperature_2m_max") || []
    lows  = data.dig("daily", "temperature_2m_min") || []

    daily = daily_dates.zip(highs, lows).map do |date, hi, lo|
      { date: date, high_c: hi, low_c: lo }
    end

    today = daily.first || {}

    {
      current_c: current_c,
      observed_at: observed_at,
      today_high_c: today[:high_c],
      today_low_c: today[:low_c],
      daily: daily.first(5)
    }
  rescue JSON::ParserError
    nil
  end

  def self.parse_time(str)
    return nil unless str
    Time.parse(str) rescue nil
  end
end
