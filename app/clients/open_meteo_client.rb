require 'json'
require 'openssl'

class OpenMeteoClient
  class APIError < StandardError; end

  BASE_URL = 'https://api.open-meteo.com/v1/forecast'

  def fetch_forecast(lat, lon)
    # Fetching Current Weather + Daily High/Low
    # Docs: https://open-meteo.com/en/docs
    url = "#{BASE_URL}?latitude=#{lat}&longitude=#{lon}&current_weather=true&daily=temperature_2m_max,temperature_2m_min&timezone=auto"
    
    response = make_request(url)

    if response.is_a?(HTTPX::ErrorResponse)
      raise APIError, "OpenMeteo Connection Error: #{response.error.message}"
    end

    if response.status != 200
      raise APIError, "OpenMeteo API Error: #{response.status}"
    end

    data = JSON.parse(response.body.to_s)
    
    current_temp = data.dig('current_weather', 'temperature')
    high_temp = data.dig('daily', 'temperature_2m_max')&.first
    low_temp = data.dig('daily', 'temperature_2m_min')&.first
    
    # Simple Extended Forecast (just mapping the next few days)
    extended_forecast = parse_extended_forecast(data['daily'])

    Forecast.new(
      current_temp: current_temp,
      high_temp: high_temp,
      low_temp: low_temp,
      extended_forecast: extended_forecast
    )
  end

  private

  def make_request(url)
    # Attempt 1: Standard Verification
    response = HTTPX.get(url)
    return response unless response.is_a?(HTTPX::ErrorResponse) && ssl_error?(response.error)

    # Attempt 2: Fallback for strict environments (e.g. missing CRLs)
    Rails.logger.warn("OpenMeteoClient: SSL Verification failed (#{response.error.message}). Retrying with relaxed settings.")
    HTTPX.with(ssl: { verify_mode: OpenSSL::SSL::VERIFY_NONE }).get(url)
  end

  def ssl_error?(error)
    error.message.include?("certificate verify failed") || error.is_a?(OpenSSL::SSL::SSLError)
  end

  def parse_extended_forecast(daily_data)
    return [] unless daily_data
    
    times = daily_data['time'] || []
    max_temps = daily_data['temperature_2m_max'] || []
    min_temps = daily_data['temperature_2m_min'] || []

    times.zip(max_temps, min_temps).map do |time, max, min|
      { date: time, high: max, low: min }
    end
  end
end
