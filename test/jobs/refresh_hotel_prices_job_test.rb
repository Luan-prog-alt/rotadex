require "test_helper"

class RefreshHotelPricesJobTest < ActiveJob::TestCase
  setup do
    @user = User.create!(
      email: "pricing-test@example.com",
      password: "password123"
    )

    @trip = @user.trips.create!(
      destination: "Lisbon, Portugal",
      start_date: Date.current + 30.days,
      end_date: Date.current + 37.days,
      travelers: 2,
      budget: 5000,
      currency: "EUR"
    )

    @hotel = @trip.saved_places.create!(
      place_id: "test-hotel-001",
      name: "Test Hotel",
      category: "hotel",
      included_in_budget: true
    )
  end

  test "preserves manually entered hotel prices" do
    @hotel.update!(
      estimated_cost: 1000,
      price_source: "Manual estimate"
    )

    with_fake_pricing(nil) do |calls|
      RefreshHotelPricesJob.perform_now(@trip.id)

      assert_empty calls
    end

    @hotel.reload

    assert_equal 1000, @hotel.estimated_cost
    assert_equal "Manual estimate", @hotel.price_source
    assert @hotel.included_in_budget
  end

  test "updates automatic hotel prices" do
    @hotel.update!(
      estimated_cost: 1500,
      price_source: "Google Hotels"
    )

    pricing = {
      estimated_cost: 1200,
      price_source: "Google Hotels",
      price_checked_at: Time.current,
      price_details: {
        "currency" => "EUR",
        "nights" => 7,
        "travelers" => 2
      }
    }

    with_fake_pricing(pricing) do |calls|
      RefreshHotelPricesJob.perform_now(@trip.id)

      assert_equal [@hotel.id], calls
    end

    @hotel.reload

    assert_equal 1200, @hotel.estimated_cost
    assert_equal "Google Hotels", @hotel.price_source
    assert_equal 3800, @trip.remaining_budget
    assert @hotel.included_in_budget
  end

  test "does not invent prices when pricing is unavailable" do
    with_fake_pricing(nil) do |calls|
      RefreshHotelPricesJob.perform_now(@trip.id)

      assert_equal [@hotel.id], calls
    end

    @hotel.reload

    assert_nil @hotel.estimated_cost
    assert_nil @hotel.price_source
  end

  test "does not request prices when travel details are missing" do
    @trip.update!(
      start_date: nil,
      end_date: nil
    )

    with_fake_pricing(nil) do |calls|
      RefreshHotelPricesJob.perform_now(@trip.id)

      assert_empty calls
    end

    assert_nil @hotel.reload.estimated_cost
  end

  test "does not request prices for restaurants" do
    @hotel.destroy!

    restaurant = @trip.saved_places.create!(
      place_id: "test-restaurant-001",
      name: "Test Restaurant",
      category: "restaurant"
    )

    with_fake_pricing(nil) do |calls|
      RefreshHotelPricesJob.perform_now(@trip.id)

      assert_empty calls
    end

    assert_nil restaurant.reload.estimated_cost
  end

  private

  def with_fake_pricing(result)
    original_new = PlacePricingService.method(:new)
    calls = []

    PlacePricingService.define_singleton_method(:new) do |place|
      calls << place.id

      fake_service = Object.new

      fake_service.define_singleton_method(:call) do
        result
      end

      fake_service
    end

    yield calls
  ensure
    PlacePricingService.define_singleton_method(:new, original_new)
  end
end
