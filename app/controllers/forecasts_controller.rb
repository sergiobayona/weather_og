class ForecastsController < ApplicationController
  def new
  end

  def show
    @address = params[:address]
    if @address.blank?
      flash.now[:alert] = "Please enter an address"
      render :new, status: :unprocessable_entity
      return
    end

    begin
      @forecast = WeatherService.call(@address)
    rescue => e
      flash.now[:alert] = "Error retrieving weather: #{e.message}"
      render :new, status: :unprocessable_entity
    end
  end
end
