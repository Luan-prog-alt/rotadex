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

      this.markers.push({
        marker: marker,
        place: place
      })
    })
  }

  filter(event) {
    if (!this.map) return

    const category = event.currentTarget.dataset.category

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

    this.fitBounds(category)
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
