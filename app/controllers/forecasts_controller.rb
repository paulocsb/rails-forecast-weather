class ForecastsController < ApplicationController
  def index
    return unless params[:q].present?

    @query = params[:q]

    result = WeatherService.for_address(@query)

    if result.success?
      @forecast = result.forecast
      @from_cache = result.from_cache
      @location = result.location
    else
      flash.now[:alert] = result.error_message
    end
  end
end
