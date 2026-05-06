import Foundation
import SwiftUI
import CoreLocation

@MainActor
final class WeatherViewModel: ObservableObject {
    @Published var currentWeather: WeatherData?
    @Published var forecast: [ForecastDay] = []
    @Published var searchResults: [GeocodingResult] = []
    @Published var favorites: [City] = [] {
        didSet { saveFavorites() }
    }
    @Published var isLoading = false
    @Published var isSearching = false
    @Published var errorMessage: String?
    @Published var isCelsius = true
    @Published var selectedTab: Int = 0

    private let service = WeatherService.shared
    private let locationManager = LocationManager()

    init() {
        loadFavorites()
        locationManager.onLocation = { [weak self] location in
            Task { [weak self] in
                await self?.fetchWeatherForCurrentLocation(location)
            }
        }
        locationManager.onError = { [weak self] message in
            self?.errorMessage = message
        }
    }

    func fetchWeather(latitude: Double, longitude: Double, cityName: String) async {
        withAnimation(.easeInOut(duration: 0.45)) { isLoading = true }
        errorMessage = nil
        do {
            let (weather, days) = try await service.fetchWeather(
                latitude: latitude, longitude: longitude, cityName: cityName
            )
            withAnimation(.easeInOut(duration: 0.5)) {
                currentWeather = weather
                forecast = days
                isLoading = false
            }
        } catch {
            withAnimation(.easeInOut(duration: 0.45)) { isLoading = false }
            errorMessage = error.localizedDescription
        }
    }

    func refreshWeather() async {
        guard let w = currentWeather else { return }
        await fetchWeather(latitude: w.latitude, longitude: w.longitude, cityName: w.cityName)
    }

    func requestCurrentLocation() {
        locationManager.requestLocation()
    }

    func searchCities(_ query: String) async {
        let q = query.trimmingCharacters(in: .whitespaces)
        guard !q.isEmpty else { searchResults = []; return }
        isSearching = true
        defer { isSearching = false }
        do { searchResults = try await service.searchCities(q) }
        catch { searchResults = [] }
    }

    func isFavorited(_ result: GeocodingResult) -> Bool {
        favorites.contains { $0.name == result.name && $0.country == result.country }
    }

    func toggleFavorite(_ result: GeocodingResult) {
        if let idx = favorites.firstIndex(where: { $0.name == result.name && $0.country == result.country }) {
            favorites.remove(at: idx)
        } else {
            favorites.append(City(name: result.name, country: result.country,
                                  region: result.admin1,
                                  latitude: result.latitude, longitude: result.longitude))
        }
    }

    func deleteFavorites(at offsets: IndexSet) {
        favorites.remove(atOffsets: offsets)
    }

    func formatted(_ celsius: Double) -> String {
        "\(formattedValue(celsius))°\(isCelsius ? "C" : "F")"
    }

    func formattedValue(_ celsius: Double) -> Int {
        let v = isCelsius ? celsius : celsius * 9 / 5 + 32
        return Int(v.rounded())
    }

    private func fetchWeatherForCurrentLocation(_ location: CLLocation) async {
        let geocoder = CLGeocoder()
        let cityName: String
        if let placemark = try? await geocoder.reverseGeocodeLocation(location).first {
            cityName = placemark.locality ?? placemark.name ?? "My Location"
        } else {
            cityName = "My Location"
        }
        selectedTab = 0
        await fetchWeather(
            latitude: location.coordinate.latitude,
            longitude: location.coordinate.longitude,
            cityName: cityName
        )
    }

    private func saveFavorites() {
        if let data = try? JSONEncoder().encode(favorites) {
            UserDefaults.standard.set(data, forKey: "favorites")
        }
    }

    private func loadFavorites() {
        guard let data = UserDefaults.standard.data(forKey: "favorites"),
              let saved = try? JSONDecoder().decode([City].self, from: data)
        else { return }
        favorites = saved
    }
}
