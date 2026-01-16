require 'rails_helper'

RSpec.describe GeocodingService do
  describe '.call' do
    let(:address) { '1600 Amphitheatre Parkway, Mountain View, CA' }

    it 'returns coordinates and zip code for a valid address' do
      result = described_class.call(address)

      expect(result).to be_a(GeocodingService::Result)
      expect(result.lat).to be_present
      expect(result.lon).to be_present
      expect(result.zip_code).to be_present
    end

    # Simple mock behavior for now
    it 'returns a fixed location for testing purposes' do
      result = described_class.call('Use Default')
      
      expect(result.lat).to eq(37.3382)
      expect(result.lon).to eq(-121.8863)
      expect(result.zip_code).to eq('95113') # San Jose
    end
  end
end
