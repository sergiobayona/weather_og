class WeatherService
  CACHE_TTL = 30.minutes

  def self.call(address)
    new(address).call
  end

  def initialize(address)
    @address = address
    @geocoding_service = GeocodingService
    @weather_client = OpenMeteoClient.new
  end

  def call
    geo_location = @geocoding_service.call(@address)
    cache_key = "weather_forecast:#{geo_location.zip_code}"

    # Check cache
    cached_data = Rails.cache.read(cache_key)

    if cached_data
      # If found, return it with cached=true
      # We need to recreate the object or update the flag. 
      # Since Forecast is immutable, we return a new one or modify it if it weren't.
      # But Forecast IS immutable. So let's handle this.
      # Serialization might turn it into a hash if we aren't careful, 
      # but Rails cache can store objects.
      
      return Forecast.new(
        current_temp: cached_data.current_temp,
        high_temp: cached_data.high_temp,
        low_temp: cached_data.low_temp,
        extended_forecast: cached_data.extended_forecast,
        cached: true
      )
    end

    # Cache Miss
    forecast = @weather_client.fetch_forecast(geo_location.lat, geo_location.lon)
    
    # Write to cache
    Rails.cache.write(cache_key, forecast, expires_in: CACHE_TTL)

    forecast
  end
end
