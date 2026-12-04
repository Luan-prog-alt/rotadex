class FlightSearchService
  def self.call(trip, from:, to:)
    new(trip, from, to).call
  end

  def initialize(trip, from, to)
    @trip = trip
    @from = from.to_s.strip.upcase
    @to = to.to_s.strip.upcase
  end

  def call
    return [] unless valid_codes?
    return [] unless @trip.dates_defined?
    return [] unless @trip.travelers.present?
    return [] unless @trip.currency.present?
    return [] if @trip.end_date < @trip.start_date
    return [] if @trip.start_date < Date.current

    results = client.search(
      departure_id: @from,
      arrival_id: @to,
      outbound_date: @trip.start_date.to_s,
      return_date: @trip.end_date.to_s,
      adults: @trip.travelers,
      currency: @trip.currency,
      hl: "en"
    )

    if results[:error].present?
      Rails.logger.warn("Flight search error: #{results[:error]}")
      return []
    end

    link = results.dig(:search_metadata, :google_flights_url)
    flights = Array(results[:best_flights]) + Array(results[:other_flights])

    flights.first(8).map { |flight| build_flight(flight, link) }
  rescue StandardError => e
    Rails.logger.warn("Flight search failed: #{e.class}: #{e.message}")
    []
  end

  private

  def build_flight(flight, link)
    legs = Array(flight[:flights])
    first_leg = legs.first || {}

    {
      place_id: flight_id(first_leg),
      name: "#{first_leg[:airline]} · #{@from} → #{@to}",
      details: [
        departure_text(first_leg.dig(:departure_airport, :time)),
        duration_text(flight[:total_duration]),
        stops_text(legs.size - 1)
      ].compact.join(" · "),
      price: flight[:price],
      thumbnail: flight[:airline_logo] || first_leg[:airline_logo],
      link: link
    }
  end

  def flight_id(leg)
    time = leg.dig(:departure_airport, :time)

    "flight-#{@from}-#{@to}-#{leg[:flight_number]}-#{time}".parameterize
  end

  def departure_text(time)
    return if time.blank?

    Time.zone.parse(time).strftime("%b %-d, %H:%M")
  end

  def duration_text(minutes)
    return if minutes.blank?

    "#{minutes / 60}h #{minutes % 60}min"
  end

  def stops_text(stops)
    return "Nonstop" if stops <= 0

    stops == 1 ? "1 stop" : "#{stops} stops"
  end

  def valid_codes?
    [@from, @to].all? { |code| code.match?(/\A[A-Z]{3}\z/) }
  end

  def client
    SerpApi::Client.new(
      engine: "google_flights",
      api_key: ENV.fetch("SERPAPI_API_KEY")
    )
  end
end
