require 'rails_helper'

RSpec.describe "Forecasts", type: :request do
  describe "GET /" do
    it "renders the input form" do
      get root_path
      expect(response).to have_http_status(:success)
      expect(response.body).to include("Weather Forecast")
      expect(response.body).to include("Enter Address or Zip Code")
    end
  end

  describe "GET /forecast" do
    let(:address) { "123 Main St" }
    
    before do
      # Mock the service to decouple from external APIs in this test
      allow(WeatherService).to receive(:call).with(address).and_return(
        Forecast.new(
          current_temp: 70,
          high_temp: 75,
          low_temp: 65,
          extended_forecast: [],
          cached: false
        )
      )
    end

    it "renders the forecast when address is provided" do
      get forecast_path, params: { address: address }
      
      expect(response).to have_http_status(:success)
      expect(response.body).to include("70")
      expect(response.body).to include("Live")
    end

    it "redirects to new if address is missing" do
      get forecast_path
      expect(response).to have_http_status(:unprocessable_entity)
      expect(response.body).to include("Please enter an address")
    end
  end
end
