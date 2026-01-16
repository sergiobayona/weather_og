class GeocodingService
  Result = Data.define(:lat, :lon, :zip_code, :display_name)

  def self.call(address)
    new(address).call
  end

  def initialize(address)
    @address = address
  end

  def call
    # In a real enterprise app, we would call a provider like Google Maps or Mapbox here.
    # For this exercise, and to allow strictly offline/free usage, we will return 
    # a mocked location (San Jose, CA) or try to parse a zip if present.
    
    # Mock Logic:
    # If the address contains a 5-digit zip, rely on that.
    # Otherwise, default to San Jose, CA.
    
    extracted_zip = @address.scan(/\b\d{5}\b/).first
    
    if extracted_zip
      # Very rough approx implementation "hashing" zip to lat/lon just to show variance
      # or just return constant. Let's return constant for reliability.
      Result.new(
        lat: 37.7749, 
        lon: -122.4194, 
        zip_code: extracted_zip,
        display_name: @address
      )
    else
      # Default to San Jose
      Result.new(
        lat: 37.3382, 
        lon: -121.8863, 
        zip_code: '95113', 
        display_name: 'San Jose, CA'
      )
    end
  end
end
