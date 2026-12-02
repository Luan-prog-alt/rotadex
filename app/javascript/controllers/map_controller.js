import { Controller } from "@hotwired/stimulus"
import mapboxgl from "mapbox-gl"

export default class extends Controller {
  static values = {
    apiKey: String,
    places: Array
  }

  connect() {
    if (!this.apiKeyValue || !this.placesValue.length) return

    mapboxgl.accessToken = this.apiKeyValue

    this.map = new mapboxgl.Map({
      container: this.element,
      style: "mapbox://styles/mapbox/streets-v12"
    })

    this.map.addControl(new mapboxgl.NavigationControl())

    this.addMarkers()
    this.fitBounds()
  }

  addMarkers() {
    this.placesValue.forEach((place, index) => {
      const marker = document.createElement("div")

      marker.className = "hotel-map-marker"
      marker.textContent = index + 1

      new mapboxgl.Marker(marker)
        .setLngLat([place.longitude, place.latitude])
        .setPopup(
          new mapboxgl.Popup({ offset: 25 })
            .setText(place.name)
        )
        .addTo(this.map)
    })
  }

  fitBounds() {
    const bounds = new mapboxgl.LngLatBounds()

    this.placesValue.forEach((place) => {
      bounds.extend([place.longitude, place.latitude])
    })

    this.map.fitBounds(bounds, {
      padding: 50,
      maxZoom: 14,
      duration: 0
    })
  }

  disconnect() {
    this.map?.remove()
  }
}
