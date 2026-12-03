import { Controller } from "@hotwired/stimulus"
import mapboxgl from "mapbox-gl"

export default class extends Controller {
  static targets = ["canvas", "filterButton"]

  static values = {
    apiKey: String,
    places: Array
  }

  connect() {
    if (!this.apiKeyValue || !this.placesValue.length) return

    this.markers = []
    this.activeCategory = "all"

    mapboxgl.accessToken = this.apiKeyValue

    this.map = new mapboxgl.Map({
      container: this.canvasTarget,
      style: "mapbox://styles/mapbox/streets-v12"
    })

    this.map.addControl(new mapboxgl.NavigationControl())

    this.addMarkers()
    this.fitBounds()
  }

  addMarkers() {
    this.placesValue.forEach((place, index) => {
      const element = document.createElement("div")

      element.className = "hotel-map-marker"
      element.textContent = index + 1

      const marker = new mapboxgl.Marker(element)
        .setLngLat([place.longitude, place.latitude])
        .setPopup(
          new mapboxgl.Popup({ offset: 25 })
            .setText(place.name)
        )
        .addTo(this.map)

      element.addEventListener("click", () => {
        this.highlightPlace(place.place_id)
      })

      this.markers.push({
        marker: marker,
        place: place
      })
    })
  }

  filter(event) {
    if (!this.map) return

    this.applyFilter(event.currentTarget.dataset.category)
  }

  applyFilter(category, fit = true) {
    this.activeCategory = category

    this.filterButtonTargets.forEach(button => {
      button.setAttribute(
        "aria-pressed",
        button.dataset.category === category
      )
    })

    this.markers.forEach(({ marker, place }) => {
      const visible =
        category === "all" || place.category === category

      if (visible) {
        marker.addTo(this.map)
      } else {
        marker.remove()
      }
    })

    if (fit) this.fitBounds(category)
  }

  focusPlace(event) {
    if (!this.map) return

    const placeId = event.detail.placeId

    const selected = this.markers.find(({ place }) =>
      place.place_id === placeId
    )

    if (!selected) return

    const { marker, place } = selected

    if (
      this.activeCategory !== "all" &&
      this.activeCategory !== place.category
    ) {
      this.applyFilter("all", false)
    }

    this.map.flyTo({
      center: [place.longitude, place.latitude],
      zoom: 15,
      duration: 1000
    })

    this.highlightPlace(placeId, false)

    if (!marker.getPopup().isOpen()) {
      marker.togglePopup()
    }
  }

  highlightPlace(placeId, scroll = true) {
    if (!placeId) return

    this.markers.forEach(({ marker, place }) => {
      marker.getElement().classList.toggle(
        "is-selected",
        place.place_id === placeId
      )

      if (
        place.place_id !== placeId &&
        marker.getPopup()?.isOpen()
      ) {
        marker.getPopup().remove()
      }
    })

    let selectedCard = null

    document.querySelectorAll(".hotel-card[data-place-id]")
      .forEach(card => {
        const selected = card.dataset.placeId === placeId

        card.classList.toggle("is-selected", selected)

        if (selected) selectedCard = card
      })

    if (scroll && selectedCard) {
      selectedCard.scrollIntoView({
        behavior: "smooth",
        block: "nearest"
      })
    }
  }

  fitBounds(category = "all") {
    const places = this.placesValue.filter(place =>
      category === "all" || place.category === category
    )

    if (!places.length) return

    const bounds = new mapboxgl.LngLatBounds()

    places.forEach(place => {
      bounds.extend([place.longitude, place.latitude])
    })

    this.map.fitBounds(bounds, {
      padding: 50,
      maxZoom: 14,
      duration: 0
    })
  }

  disconnect() {
    this.markers?.forEach(({ marker }) => marker.remove())
    this.map?.remove()
  }
}
