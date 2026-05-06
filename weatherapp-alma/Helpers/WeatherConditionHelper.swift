import SwiftUI

enum WeatherCondition: Equatable {
    case clearDay, clearNight
    case mainlyClear, partlyCloudy, overcast
    case fog, drizzle, rain, snow, rainShowers, snowShowers, thunderstorm

    // Maps WMO weather interpretation codes
    static func from(code: Int, isDay: Bool) -> WeatherCondition {
        switch code {
        case 0:          return isDay ? .clearDay : .clearNight
        case 1:          return .mainlyClear
        case 2:          return .partlyCloudy
        case 3:          return .overcast
        case 45, 48:     return .fog
        case 51...57:    return .drizzle
        case 61...67:    return .rain
        case 71...77:    return .snow
        case 80...82:    return .rainShowers
        case 85, 86:     return .snowShowers
        case 95, 96, 99: return .thunderstorm
        default:         return isDay ? .clearDay : .clearNight
        }
    }

    var label: String {
        switch self {
        case .clearDay:     return "Clear Sky"
        case .clearNight:   return "Clear Night"
        case .mainlyClear:  return "Mainly Clear"
        case .partlyCloudy: return "Partly Cloudy"
        case .overcast:     return "Overcast"
        case .fog:          return "Foggy"
        case .drizzle:      return "Drizzle"
        case .rain:         return "Rain"
        case .snow:         return "Snow"
        case .rainShowers:  return "Rain Showers"
        case .snowShowers:  return "Snow Showers"
        case .thunderstorm: return "Thunderstorm"
        }
    }

    var symbolName: String {
        switch self {
        case .clearDay:     return "sun.max.fill"
        case .clearNight:   return "moon.stars.fill"
        case .mainlyClear:  return "sun.haze.fill"
        case .partlyCloudy: return "cloud.sun.fill"
        case .overcast:     return "cloud.fill"
        case .fog:          return "cloud.fog.fill"
        case .drizzle:      return "cloud.drizzle.fill"
        case .rain:         return "cloud.rain.fill"
        case .snow:         return "cloud.snow.fill"
        case .rainShowers:  return "cloud.heavyrain.fill"
        case .snowShowers:  return "cloud.sleet.fill"
        case .thunderstorm: return "cloud.bolt.rain.fill"
        }
    }

    var gradientColors: [Color] {
        switch self {
        case .clearDay:
            return [Color(hue: 0.58, saturation: 0.55, brightness: 1.0),
                    Color(hue: 0.12, saturation: 0.60, brightness: 1.0)]
        case .clearNight:
            return [Color(hue: 0.67, saturation: 0.80, brightness: 0.18),
                    Color(hue: 0.67, saturation: 0.60, brightness: 0.38)]
        case .mainlyClear:
            return [Color(hue: 0.57, saturation: 0.45, brightness: 0.95),
                    Color(hue: 0.10, saturation: 0.50, brightness: 1.00)]
        case .partlyCloudy:
            return [Color(hue: 0.57, saturation: 0.30, brightness: 0.90),
                    Color(hue: 0.60, saturation: 0.15, brightness: 0.82)]
        case .overcast:
            return [Color(hue: 0.60, saturation: 0.10, brightness: 0.65),
                    Color(hue: 0.60, saturation: 0.05, brightness: 0.78)]
        case .fog:
            return [Color(hue: 0.60, saturation: 0.05, brightness: 0.78),
                    Color(hue: 0.60, saturation: 0.03, brightness: 0.92)]
        case .drizzle:
            return [Color(hue: 0.60, saturation: 0.35, brightness: 0.60),
                    Color(hue: 0.60, saturation: 0.25, brightness: 0.75)]
        case .rain, .rainShowers:
            return [Color(hue: 0.62, saturation: 0.55, brightness: 0.40),
                    Color(hue: 0.62, saturation: 0.45, brightness: 0.60)]
        case .snow, .snowShowers:
            return [Color(hue: 0.60, saturation: 0.18, brightness: 0.82),
                    Color(hue: 0.60, saturation: 0.08, brightness: 0.96)]
        case .thunderstorm:
            return [Color(hue: 0.70, saturation: 0.50, brightness: 0.18),
                    Color(hue: 0.72, saturation: 0.40, brightness: 0.40)]
        }
    }

    var symbolColor: Color {
        switch self {
        case .clearDay, .mainlyClear:  return .yellow
        case .clearNight:              return .white
        case .partlyCloudy:            return Color(white: 0.92)
        case .overcast, .fog:          return Color(white: 0.80)
        case .drizzle:                 return Color(hue: 0.58, saturation: 0.30, brightness: 0.90)
        case .rain, .rainShowers:      return Color(hue: 0.58, saturation: 0.50, brightness: 0.90)
        case .snow, .snowShowers:      return .white
        case .thunderstorm:            return Color(hue: 0.12, saturation: 0.80, brightness: 0.95)
        }
    }
}
