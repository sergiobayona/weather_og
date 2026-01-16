require 'rails_helper'

RSpec.describe OpenMeteoClient do
  describe '#fetch_forecast' do
    let(:lat) { 37.7749 }
    let(:lon) { -122.4194 }
    let(:client) { described_class.new }

    context 'when API call is successful' do
      let(:mock_response_body) do
        {
          "current_weather" => { "temperature" => 20.5 },
          "daily" => {
            "temperature_2m_max" => [22.0, 23.0],
            "temperature_2m_min" => [10.0, 11.0],
            "time" => ["2023-10-01", "2023-10-02"]
          }
        }.to_json
      end

      before do
        # Stubbing HTTPX.get to return a mock response
        response_double = instance_double(HTTPX::Response, status: 200, body: mock_response_body)
        allow(HTTPX).to receive(:get).and_return(response_double)
      end

      it 'returns a Forecast object with correct data' do
        result = client.fetch_forecast(lat, lon)

        expect(result).to be_a(Forecast)
        expect(result.current_temp).to eq(20.5)
        expect(result.high_temp).to eq(22.0)
        expect(result.low_temp).to eq(10.0)
        expect(result.extended_forecast).not_to be_empty
      end
    end

    context 'when API call fails' do
      before do
        response_double = instance_double(HTTPX::Response, status: 500, body: 'Error')
        allow(HTTPX).to receive(:get).and_return(response_double)
      end

      it 'raises an APIError' do
        expect { client.fetch_forecast(lat, lon) }.to raise_error(OpenMeteoClient::APIError)
      end
    end

    context 'when connection fails (HTTPX::ErrorResponse)' do
      let(:error_response) { instance_double(HTTPX::ErrorResponse, error: StandardError.new("DNS Error")) }

      before do
        allow(HTTPX).to receive(:get).and_return(error_response)
        allow(error_response).to receive(:is_a?).with(HTTPX::ErrorResponse).and_return(true)
      end

      it 'raises an APIError with connection message' do
        expect { client.fetch_forecast(lat, lon) }.to raise_error(OpenMeteoClient::APIError, /DNS Error/)
      end
    end
  end
end
