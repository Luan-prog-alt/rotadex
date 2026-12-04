require "json"
require "uri"

class PlacePricingService
  def initialize(saved_place)
    @place = saved_place
    @trip = saved_place.trip
  end

  def call
    case @place.category
    when "hotel"
      search_hotel
    else
      nil
    end
  end

  private

  def search_hotel
    return nil unless @trip.dates_defined?
    return nil unless @trip.travelers.present?
    return nil unless @trip.currency.present?

    return nil if @trip.start_date < Date.current
    return nil if @trip.end_date <= @trip.start_date

    client = SerpApi::Client.new(
      engine: "google_hotels",
      api_key: ENV.fetch("SERPAPI_API_KEY")
    )

    results = client.search(
      q: "#{@place.name} #{@place.address}",
      check_in_date: @trip.start_date.to_s,
      check_out_date: @trip.end_date.to_s,
      adults: @trip.travelers,
      currency: @trip.currency,
      hl: "en"
    )

    if results[:error].present?
      Rails.logger.warn(
        "Hotel pricing error: #{results[:error]}"
      )

      return nil
    end

    extract_hotel_price(results)
  end

  def extract_hotel_price(results)
    data = JSON.parse(results.to_json, symbolize_names: true)

    return nil unless data[:name].to_s.strip.casecmp?(
      @place.name.to_s.strip
    )

    return nil unless data.dig(
      :search_parameters, :currency
    ) == @trip.currency

    nights = (@trip.end_date - @trip.start_date).to_i

    return nil unless nights.positive?

    offers = Array(data[:prices]).select do |offer|
      offer[:num_guests].to_i == @trip.travelers
    end

    offer = offers.find do |item|
      matching_dates?(item[:link]) &&
        valid_price?(item.dig(:total_rate, :extracted_after_taxes_fees))
    end

    if offer
      total = offer[:total_rate]
      nightly = offer[:rate_per_night] || {}

      estimated_cost = total[:extracted_after_taxes_fees]
      nightly_rate = nightly[:extracted_after_taxes_fees]
      pricing_type = "quoted"
      source_url = offer[:link]
    else
      offer = offers.find do |item|
        valid_price?(
          item.dig(:rate_per_night, :extracted_after_taxes_fees)
        )
      end

      return nil unless offer

      nightly = offer[:rate_per_night]
      nightly_rate = nightly[:extracted_after_taxes_fees]

      estimated_cost = nightly_rate * nights
      pricing_type = "projected"
      source_url = data[:link]
    end

    {
      estimated_cost: estimated_cost,
      price_source: "Google Hotels",
      price_source_url: source_url,
      price_checked_at: Time.current,
      price_details: {
        provider: offer[:source],
        currency: @trip.currency,
        nights: nights,
        travelers: @trip.travelers,
        check_in: @trip.start_date.to_s,
        check_out: @trip.end_date.to_s,
        nightly_rate: nightly_rate,
        pricing_type: pricing_type,
        taxes_included: true,
        dates_match: matching_dates?(offer[:link])
      }
    }
  end

  def matching_dates?(link)
    return false if link.blank?

    uri = URI.parse(link)
    params = URI.decode_www_form(uri.query.to_s).to_h

    if params["pcurl"].present?
      booking_uri = URI.parse(params["pcurl"])

      params = URI.decode_www_form(
        booking_uri.query.to_s
      ).to_h
    end

    params["checkin"] == @trip.start_date.to_s &&
      params["checkout"] == @trip.end_date.to_s
  rescue URI::InvalidURIError, ArgumentError
    false
  end

  def valid_price?(price)
    price.is_a?(Numeric) && price.positive?
  end
end
