require 'net/http'
require 'json'

class BalloonFetcher
  def self.fetch_all
    urls = (0..23).map { |h| URI("https://a.windbornesystems.com/treasure/#{h.to_s.rjust(2, "0")}.json") }

    futures = urls.map do |url|
      Concurrent::Promises.future do
        begin
          response = Net::HTTP.get(url)
          arrs = JSON.parse(response) rescue []
          arrs.map { |arr| { "lat" => arr[0], "lon" => arr[1], "altitude" => arr[2] } }
        rescue
          []
        end
      end
    end

    futures.map.with_index do |f, i|
      { hour: i.to_s.rjust(2, "0"), data: f.value! }
    end
  end
end
