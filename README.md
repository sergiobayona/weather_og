# Weather Forecast App (Weather OG)

This is a Ruby on Rails application that retrieves and displays weather forecasts for a given address.

## Features
- **Address Resolution**: Converts addresses to coordinates and Zip Code (Stubbed for stability).
- **Weather Data**: Connects to OpenMeteo API to retrieve Current Temp, High/Low, and Extended Forecast.
- **Caching**: Caches forecast data for 30 minutes by Zip Code.
- **UI**: Clean, responsive interface with visual indicators for Cached vs Live data.

## Setup
1. **Ruby Version**: 3.3.8
2. **Install Dependencies**:
   ```bash
   bundle install
   ```
3. **Run Tests**:
   ```bash
   bundle exec rspec
   ```
4. **Start Server**:
   ```bash
   bin/rails server
   ```
5. **Visit**: `http://localhost:3000`

## Architecture
- **Services**:
    - `GeocodingService`: Handles address-to-coordinate conversion.
    - `WeatherService`: Orchestrates data fetching and caching.
- **Clients**:
    - `OpenMeteoClient`: Adapts the OpenMeteo JSON API.
- **Models**:
    - `Forecast`: Immutable Value Object ensuring consistent data passing.

## Implementation Notes
- **API**: Uses OpenMeteo (free, no key required).
- **Geocoding**: Currently mocked to ensure offline working capability and test stability.
- **Caching**: Configured with MemoryStore for simplicity but designed to be swappable (e.g., Redis).
