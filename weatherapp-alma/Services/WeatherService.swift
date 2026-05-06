import Foundation

// MARK: - Geocoding

struct GeocodingResult: Identifiable, Codable, Hashable {
    let id: Int
    let name: String
    let latitude: Double
    let longitude: Double
    let country: String
    let admin1: String?

    var displayName: String {
        if let region = admin1 { return "\(name), \(region), \(country)" }
        return "\(name), \(country)"
    }
}

// MARK: - API response models (private)

private struct GeocodingResponse: Codable {
    let results: [GeocodingResult]?
}

private struct OpenMeteoResponse: Codable {
    let current: CurrentResponse
    let daily: DailyResponse

    struct CurrentResponse: Codable {
        let temperature2m: Double
        let relativeHumidity2m: Int
        let apparentTemperature: Double
        let weatherCode: Int
        let windSpeed10m: Double
        let isDay: Int

        enum CodingKeys: String, CodingKey {
            case temperature2m = "temperature_2m"
            case relativeHumidity2m = "relative_humidity_2m"
            case apparentTemperature = "apparent_temperature"
            case weatherCode = "weather_code"
            case windSpeed10m = "wind_speed_10m"
            case isDay = "is_day"
        }
    }

    struct DailyResponse: Codable {
        let time: [String]
        let weatherCode: [Int]
        let temperature2mMax: [Double]
        let temperature2mMin: [Double]

        enum CodingKeys: String, CodingKey {
            case time
            case weatherCode = "weather_code"
            case temperature2mMax = "temperature_2m_max"
            case temperature2mMin = "temperature_2m_min"
        }
    }
}

// MARK: - Errors

enum WeatherServiceError: LocalizedError {
    case invalidURL, noResults, networkError(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:          return "Invalid request URL."
        case .noResults:           return "No cities found for that search."
        case .networkError(let m): return "Network error: \(m)"
        }
    }
}

// MARK: - Service

final class WeatherService {
    static let shared = WeatherService()
    private let decoder = JSONDecoder()
    private init() {}

    func searchCities(_ query: String) async throws -> [GeocodingResult] {
        guard !query.isEmpty,
              let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
              let url = URL(string:
                "https://geocoding-api.open-meteo.com/v1/search?name=\(encoded)&count=10&language=en&format=json")
        else { throw WeatherServiceError.invalidURL }

        let (data, _) = try await URLSession.shared.data(from: url)
        let response = try decoder.decode(GeocodingResponse.self, from: data)
        return response.results ?? []
    }

    func fetchWeather(latitude: Double, longitude: Double, cityName: String) async throws -> (WeatherData, [ForecastDay]) {
        let params =
            "latitude=\(latitude)&longitude=\(longitude)" +
            "&current=temperature_2m,relative_humidity_2m,apparent_temperature,weather_code,wind_speed_10m,is_day" +
            "&daily=weather_code,temperature_2m_max,temperature_2m_min" +
            "&forecast_days=5&timezone=auto"
        guard let url = URL(string: "https://api.open-meteo.com/v1/forecast?\(params)") else {
            throw WeatherServiceError.invalidURL
        }

        let (data, _) = try await URLSession.shared.data(from: url)
        let r = try decoder.decode(OpenMeteoResponse.self, from: data)
        let c = r.current

        let weather = WeatherData(
            cityName: cityName,
            latitude: latitude, longitude: longitude,
            temperature: c.temperature2m,
            feelsLike: c.apparentTemperature,
            humidity: c.relativeHumidity2m,
            windSpeed: c.windSpeed10m,
            weatherCode: c.weatherCode,
            isDay: c.isDay == 1
        )

        let fmt = DateFormatter()
        fmt.dateFormat = "yyyy-MM-dd"
        let forecast: [ForecastDay] = r.daily.time.enumerated().compactMap { i, dateStr in
            guard let date = fmt.date(from: dateStr),
                  i < r.daily.weatherCode.count,
                  i < r.daily.temperature2mMax.count,
                  i < r.daily.temperature2mMin.count
            else { return nil }
            return ForecastDay(
                date: date,
                maxTemp: r.daily.temperature2mMax[i],
                minTemp: r.daily.temperature2mMin[i],
                weatherCode: r.daily.weatherCode[i]
            )
        }

        return (weather, forecast)
    }
}
