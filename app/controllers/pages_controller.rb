class PagesController < ApplicationController
  skip_before_action :authenticate_user!, only: :home

  def home
    return unless user_signed_in?

    @recent_trips = current_user.trips
                                .order(created_at: :desc)
                                .limit(6)

    @suggested_trips = [
      {
        title: "A weekend in Paris",
        destination: "Paris, France",
        duration: 3,
        category: "Culture & Food",
        icon: "fa-utensils",
        image: "destinations/paris.jpg"
      },
      {
        title: "Discover Japan",
        destination: "Tokyo, Japan",
        duration: 7,
        category: "Culture & Adventure",
        icon: "fa-compass",
        image: "destinations/tokyo.jpg"
      },
      {
        title: "Italian Summer",
        destination: "Amalfi Coast, Italy",
        duration: 10,
        category: "Summer & Relaxation",
        icon: "fa-umbrella-beach",
        image: "destinations/amalfi.jpg"
      },
      {
        title: "Explore Portugal",
        destination: "Lisbon, Portugal",
        duration: 5,
        category: "Culture & History",
        icon: "fa-landmark",
        image: "destinations/lisbon.jpg"
      },
      {
        title: "New York Escape",
        destination: "New York, USA",
        duration: 5,
        category: "City Break",
        icon: "fa-city",
        image: "destinations/new-york.jpg"
      },
      {
        title: "Swiss Alps Adventure",
        destination: "Swiss Alps, Switzerland",
        duration: 7,
        category: "Nature & Adventure",
        icon: "fa-mountain",
        image: "destinations/swiss-alps.jpg"
      }
    ]
  end
end
