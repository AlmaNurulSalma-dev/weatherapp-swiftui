import SwiftUI

struct ForecastView: View {
    let forecast: [ForecastDay]
    let condition: WeatherCondition
    @EnvironmentObject var viewModel: WeatherViewModel

    var body: some View {
        VStack(spacing: 0) {
            header
            Divider().background(Color.white.opacity(0.25))
            ForEach(Array(forecast.enumerated()), id: \.element.id) { idx, day in
                ForecastRow(day: day)
                if idx < forecast.count - 1 {
                    Divider().background(Color.white.opacity(0.18)).padding(.horizontal, 16)
                }
            }
        }
        .background(RoundedRectangle(cornerRadius: 20).fill(Color.white.opacity(0.12)))
        .padding(.horizontal, 16)
        .padding(.bottom, 36)
    }

    private var header: some View {
        HStack(spacing: 6) {
            Image(systemName: "calendar")
                .font(.caption.weight(.semibold))
            Text("5-DAY FORECAST")
                .font(.caption.weight(.semibold))
                .tracking(0.5)
        }
        .foregroundColor(.white.opacity(0.70))
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

private struct ForecastRow: View {
    let day: ForecastDay
    @EnvironmentObject var viewModel: WeatherViewModel

    private var cond: WeatherCondition {
        WeatherCondition.from(code: day.weatherCode, isDay: true)
    }

    private var dayLabel: String {
        if Calendar.current.isDateInToday(day.date) { return "Today" }
        let fmt = DateFormatter()
        fmt.dateFormat = "EEE"
        return fmt.string(from: day.date)
    }

    var body: some View {
        HStack {
            Text(dayLabel)
                .font(.body.weight(.medium))
                .foregroundColor(.white)
                .frame(width: 52, alignment: .leading)

            Image(systemName: cond.symbolName)
                .font(.body)
                .foregroundColor(cond.symbolColor)
                .frame(width: 28)

            Text(cond.label)
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.72))
                .lineLimit(1)

            Spacer()

            HStack(spacing: 4) {
                Text(viewModel.formatted(day.minTemp))
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.55))
                Text("–")
                    .foregroundColor(.white.opacity(0.35))
                    .font(.subheadline)
                Text(viewModel.formatted(day.maxTemp))
                    .font(.subheadline.bold())
                    .foregroundColor(.white)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 13)
    }
}
