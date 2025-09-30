require "net/http"
require "json"

class BalloonsController < ApplicationController
  WEATHER_CACHE = {}

  # GET /balloons
  def index
    data = Rails.cache.read("balloons_data")

    if data.nil?
      Rails.logger.warn("Cache miss: fetching data inline")
      data = BalloonFetcher.fetch_all
      Rails.cache.write("balloons_data", data, expires_in: 70.minutes)
    end

    render json: { balloons: data }
  end

  # GET /balloons/weather?lat=...&lon=...
  def weather
    lat = params[:lat].to_f
    lon = params[:lon].to_f
    render json: safe_fetch_weather(lat, lon)
  end

  private

  def safe_fetch_weather(lat, lon)
    cache_key = "#{lat.round(2)},#{lon.round(2)}"
    return WEATHER_CACHE[cache_key] if WEATHER_CACHE.key?(cache_key)

    api_key = ENV["OPENWEATHER_API_KEY"]
    return {} unless api_key.present?

    url = URI("https://api.openweathermap.org/data/2.5/weather?lat=#{lat}&lon=#{lon}&appid=#{api_key}&units=metric")
    begin
      data = JSON.parse(Net::HTTP.get(url))
      weather = {
        "temp" => data.dig("main", "temp"),
        "humidity" => data.dig("main", "humidity"),
        "pressure" => data.dig("main", "pressure"),
        "wind_speed" => data.dig("wind", "speed")
      }
      WEATHER_CACHE[cache_key] = weather
      weather
    rescue
      {}
    end
  end
end
