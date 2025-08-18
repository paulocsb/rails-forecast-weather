class WeatherService
  Result = Struct.new(:success?, :forecast, :from_cache, :location, :error_message, keyword_init: true)

  def self.for_address(address)
    new(address).call
  end

  def initialize(address)
    @address = address
  end

  def call
    geo = GeocodingService.lookup(@address)
    return failure("Could not geocode that address.") unless geo&.dig(:lat) && geo&.dig(:lon)

    zip = geo[:zip] || fallback_zip_from_latlon(geo[:lat], geo[:lon])
    cache_key = "forecast:#{zip}"

    from_cache = Rails.cache.read(cache_key).present?

    forecast = Rails.cache.fetch(cache_key, expires_in: 30.minutes) do
      ForecastService.fetch(lat: geo[:lat], lon: geo[:lon])
    end

    return failure("Weather provider returned no data.") unless forecast

    Result.new(
      success?: true,
      forecast: forecast,
      from_cache: from_cache,
      location: geo.slice(:city, :state, :country, :zip, :lat, :lon)
    )
  rescue StandardError => e
    Rails.logger.error("WeatherFacade error: #{e.class} #{e.message}")
    failure("Unexpected error. Please try again.")
  end

  private

  def failure(msg)
    Result.new(success?: false, error_message: msg)
  end

  # If the area doesn’t have a postal code, cache by a stable lat/lon key.
  def fallback_zip_from_latlon(lat, lon)
    format("LAT%.3fLON%.3f", lat.to_f, lon.to_f)
  end
end
