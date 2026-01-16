require 'rails_helper'

RSpec.describe WeatherService do
  describe '.call' do
    let(:address) { '123 Test St' }
    let(:zip_code) { '90210' }
    let(:lat) { 34.0 }
    let(:lon) { -118.0 }
    
    let(:geocoding_result) { GeocodingService::Result.new(lat: lat, lon: lon, zip_code: zip_code, display_name: address) }
    let(:forecast_data) { Forecast.new(current_temp: 72, high_temp: 75, low_temp: 60, extended_forecast: []) }

    let(:weather_client) { instance_double(OpenMeteoClient) }

    let(:memory_store) { ActiveSupport::Cache::MemoryStore.new }

    before do
      allow(Rails).to receive(:cache).and_return(memory_store)
      allow(GeocodingService).to receive(:call).with(address).and_return(geocoding_result)
      allow(OpenMeteoClient).to receive(:new).and_return(weather_client)
      allow(weather_client).to receive(:fetch_forecast).with(lat, lon).and_return(forecast_data)
    end

    it 'fetches forecast from client when not cached' do
      result = described_class.call(address)

      expect(GeocodingService).to have_received(:call).with(address)
      expect(weather_client).to have_received(:fetch_forecast).with(lat, lon)
      expect(result.current_temp).to eq(72)
      expect(result.cached).to be(false)
    end

    it 'caches the result for subsequent calls' do
      # First call - Cache Miss
      first_result = described_class.call(address)
      expect(first_result.cached).to be(false)

      # Second call - Cache Hit
      # We assume the result is the same object or structurally equal
      
      second_result = described_class.call(address)
      
      # Since we verify cache usage, we expect client NOT to be called again
      expect(weather_client).to have_received(:fetch_forecast).once
      expect(second_result.cached).to be(true)
      expect(second_result.current_temp).to eq(72)
    end

    it 'uses zip code as cache key' do
      described_class.call(address)
      
      expect(Rails.cache.exist?("weather_forecast:#{zip_code}")).to be(true)
    end
  end
end
