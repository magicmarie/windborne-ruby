class FetchBalloonsJob < ApplicationJob
  queue_as :default

  def perform
    data = BalloonFetcher.fetch_all
    Rails.cache.write("balloons_data", data, expires_in: 70.minutes)
  end
end
