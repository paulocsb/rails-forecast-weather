class GeocodingService
  def self.lookup(address)
    r = Geocoder.search(address).first
    return nil unless r

    {
      lat: r.latitude&.to_f,
      lon: r.longitude&.to_f,
      zip: (r.postal_code || r.data.dig("address", "postcode")),
      city: r.city || r.data.dig("address", "town") || r.data.dig("address", "village"),
      state: r.state || r.data.dig("address", "state"),
      country: r.country
    }
  rescue StandardError => e
    Rails.logger.warn("Geocoding failed: #{e.class}: #{e.message}")
    nil
  end
end
