# Immutable Value Object for Forecast Data
class Forecast
  attr_reader :current_temp, :high_temp, :low_temp, :extended_forecast, :cached

  def initialize(current_temp:, high_temp:, low_temp:, extended_forecast: [], cached: false)
    @current_temp = current_temp
    @high_temp = high_temp
    @low_temp = low_temp
    @extended_forecast = extended_forecast
    @cached = cached
  end
end
