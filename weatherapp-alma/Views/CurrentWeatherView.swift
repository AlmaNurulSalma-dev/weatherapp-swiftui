import SwiftUI

// MARK: - Stable particle data (file-level, computed once)

private let _starData: [(x: CGFloat, y: CGFloat, size: CGFloat)] = (0..<40).map { i in
    let phi = 0.618033988749
    let x  = CGFloat((Double(i + 1) * phi).truncatingRemainder(dividingBy: 1.0))
    let y  = CGFloat((Double(i + 7) * 0.381966011251).truncatingRemainder(dividingBy: 1.0)) * 0.6
    let sz = CGFloat(2.0 + Double(i % 3) * 1.5)
    return (x, y, sz)
}

private let _rainData: [(x: CGFloat, delay: CGFloat)] = (0..<30).map { i in
    let phi = 0.618033988749
    let x = CGFloat((Double(i + 1) * phi).truncatingRemainder(dividingBy: 1.0))
    let d = CGFloat((Double(i + 3) * 0.381966011251).truncatingRemainder(dividingBy: 1.0))
    return (x, d)
}

private let _snowData: [(x: CGFloat, size: CGFloat, drift: CGFloat, delay: CGFloat)] = (0..<25).map { i in
    let phi = 0.618033988749
    let x     = CGFloat((Double(i + 1) * phi).truncatingRemainder(dividingBy: 1.0))
    let size  = CGFloat(4.0 + Double(i % 4) * 1.5)
    let drift = CGFloat((Double(i % 10) * 0.01) - 0.05)
    let delay = CGFloat((Double(i + 5) * 0.381966011251).truncatingRemainder(dividingBy: 1.0))
    return (x, size, drift, delay)
}

// MARK: - Animated background

struct WeatherBackground: View {
    let condition: WeatherCondition
    @State private var phase: CGFloat = 0

    var body: some View {
        GeometryReader { geo in
            ZStack {
                LinearGradient(
                    colors: condition.gradientColors,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                particles(geo: geo)
            }
        }
        .onAppear {
            withAnimation(.linear(duration: 6).repeatForever(autoreverses: false)) {
                phase = 1
            }
        }
    }

    @ViewBuilder
    private func particles(geo: GeometryProxy) -> some View {
        switch condition {
        case .clearDay, .mainlyClear:
            SunGlowLayer(geo: geo, phase: phase)
        case .clearNight:
            StarsLayer(geo: geo, phase: phase)
        case .partlyCloudy, .overcast:
            CloudsLayer(geo: geo, phase: phase)
        case .rain, .rainShowers, .drizzle:
            RainLayer(geo: geo, phase: phase)
        case .snow, .snowShowers:
            SnowLayer(geo: geo, phase: phase)
        case .thunderstorm:
            ThunderstormLayer(geo: geo, phase: phase)
        case .fog:
            FogLayer(geo: geo, phase: phase)
        }
    }
}

// MARK: - Particle layers

private struct SunGlowLayer: View {
    let geo: GeometryProxy
    let phase: CGFloat

    var body: some View {
        Circle()
            .fill(
                RadialGradient(
                    colors: [Color.yellow.opacity(0.55), .clear],
                    center: .center, startRadius: 0, endRadius: 150
                )
            )
            .frame(width: 300, height: 300)
            .scaleEffect(1.0 + 0.07 * sin(phase * .pi * 2))
            .position(x: geo.size.width * 0.78, y: geo.size.height * 0.15)
            .blur(radius: 18)
    }
}

private struct StarParticle: View {
    let data: (x: CGFloat, y: CGFloat, size: CGFloat)
    let geoSize: CGSize
    let phase: CGFloat
    let index: Int

    private var opacity: Double {
        0.4 + 0.6 * sin(phase * .pi * 2 + Double(index) * 0.7)
    }

    var body: some View {
        Circle()
            .fill(Color.white)
            .frame(width: data.size, height: data.size)
            .opacity(opacity)
            .position(x: geoSize.width * data.x, y: geoSize.height * data.y)
    }
}

private struct StarsLayer: View {
    let geo: GeometryProxy
    let phase: CGFloat

    var body: some View {
        ForEach(0..<_starData.count, id: \.self) { i in
            StarParticle(data: _starData[i], geoSize: geo.size, phase: phase, index: i)
        }
    }
}

private struct CloudParticle: View {
    let index: Int
    let geoSize: CGSize
    let phase: CGFloat

    private var fillOpacity: Double { 0.10 + Double(index) * 0.05 }
    private var w: CGFloat { 220 + CGFloat(index * 70) }
    private var h: CGFloat { 65 + CGFloat(index * 18) }
    private var offsetX: CGFloat { CGFloat(sin(phase * .pi * 2 + Double(index) * 1.4)) * geoSize.width * 0.07 }
    private var posX: CGFloat { geoSize.width * CGFloat(0.3 + Double(index) * 0.2) }
    private var posY: CGFloat { geoSize.height * CGFloat(0.12 + Double(index) * 0.08) }

    var body: some View {
        Ellipse()
            .fill(Color.white.opacity(fillOpacity))
            .frame(width: w, height: h)
            .offset(x: offsetX)
            .position(x: posX, y: posY)
            .blur(radius: 10)
    }
}

private struct CloudsLayer: View {
    let geo: GeometryProxy
    let phase: CGFloat

    var body: some View {
        ForEach(0..<3, id: \.self) { i in
            CloudParticle(index: i, geoSize: geo.size, phase: phase)
        }
    }
}

private struct RainLayer: View {
    let geo: GeometryProxy
    let phase: CGFloat

    var body: some View {
        ForEach(0..<_rainData.count, id: \.self) { i in
            let d = _rainData[i]
            let progress = (phase + d.delay).truncatingRemainder(dividingBy: 1.0)
            RoundedRectangle(cornerRadius: 1)
                .fill(Color.white.opacity(0.45))
                .frame(width: 1.5, height: 14)
                .position(
                    x: geo.size.width * d.x,
                    y: geo.size.height * progress
                )
        }
    }
}

private struct SnowLayer: View {
    let geo: GeometryProxy
    let phase: CGFloat

    var body: some View {
        ForEach(0..<_snowData.count, id: \.self) { i in
            let f = _snowData[i]
            let progress = (phase * 0.4 + f.delay).truncatingRemainder(dividingBy: 1.0)
            Circle()
                .fill(Color.white.opacity(0.75))
                .frame(width: f.size, height: f.size)
                .position(
                    x: geo.size.width * (f.x + f.drift * progress * 2),
                    y: geo.size.height * progress
                )
                .blur(radius: 0.8)
        }
    }
}

private struct ThunderstormLayer: View {
    let geo: GeometryProxy
    let phase: CGFloat
    @State private var lightningOpacity: Double = 0

    var body: some View {
        ZStack {
            RainLayer(geo: geo, phase: phase)
            Rectangle()
                .fill(Color.white.opacity(lightningOpacity))
                .ignoresSafeArea()
        }
        .onChange(of: Int(phase * 12) % 5) { val in
            guard val == 0 else { return }
            withAnimation(.easeOut(duration: 0.08)) { lightningOpacity = 0.55 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
                withAnimation(.easeOut(duration: 0.35)) { lightningOpacity = 0 }
            }
        }
    }
}

private struct FogBand: View {
    let index: Int
    let geoSize: CGSize
    let phase: CGFloat

    private var offsetX: CGFloat { CGFloat(sin(phase * .pi * 2 + Double(index) * 0.9)) * 38.0 }
    private var posY: CGFloat { geoSize.height * CGFloat(0.18 + Double(index) * 0.2) }

    var body: some View {
        Ellipse()
            .fill(Color.white.opacity(0.13))
            .frame(width: geoSize.width * 1.3, height: 60)
            .offset(x: offsetX)
            .position(x: geoSize.width * 0.5, y: posY)
            .blur(radius: 14)
    }
}

private struct FogLayer: View {
    let geo: GeometryProxy
    let phase: CGFloat

    var body: some View {
        ForEach(0..<4, id: \.self) { i in
            FogBand(index: i, geoSize: geo.size, phase: phase)
        }
    }
}

// MARK: - Current weather card

struct CurrentWeatherView: View {
    let weather: WeatherData
    let condition: WeatherCondition
    @EnvironmentObject var viewModel: WeatherViewModel

    var body: some View {
        VStack(spacing: 0) {
            topBar
            tempRow
            conditionRow
            statsRow
        }
        .padding(.horizontal, 24)
        .padding(.top, 56)
        .padding(.bottom, 28)
    }

    private var topBar: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text(weather.cityName)
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.white)
                    .shadow(color: .black.opacity(0.15), radius: 4, x: 0, y: 2)
            }
            Spacer()
            Toggle("", isOn: $viewModel.isCelsius)
                .toggleStyle(UnitToggleStyle())
        }
        .padding(.bottom, 16)
    }

    private var tempRow: some View {
        HStack(alignment: .center) {
            Text(viewModel.formatted(weather.temperature))
                .font(.system(size: 90, weight: .thin))
                .foregroundColor(.white)
                .shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
            Spacer()
            Image(systemName: condition.symbolName)
                .font(.system(size: 68))
                .foregroundColor(condition.symbolColor)
                .shadow(color: .black.opacity(0.2), radius: 6, x: 0, y: 3)
        }
    }

    private var conditionRow: some View {
        HStack {
            Text(condition.label)
                .font(.title3.weight(.semibold))
                .foregroundColor(.white.opacity(0.95))
            Spacer()
            Text("Feels like \(viewModel.formatted(weather.feelsLike))")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.75))
        }
        .padding(.top, 6)
        .padding(.bottom, 22)
    }

    private var statsRow: some View {
        HStack(spacing: 12) {
            StatCard(icon: "humidity.fill",
                     label: "Humidity",
                     value: "\(weather.humidity)%")
            StatCard(icon: "wind",
                     label: "Wind",
                     value: "\(Int(weather.windSpeed.rounded())) km/h")
        }
    }
}

// MARK: - Stat card

private struct StatCard: View {
    let icon: String
    let label: String
    let value: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(.white.opacity(0.85))
                .frame(width: 26)
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.caption)
                    .foregroundColor(.white.opacity(0.65))
                Text(value)
                    .font(.headline)
                    .foregroundColor(.white)
            }
            Spacer()
        }
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 14).fill(Color.white.opacity(0.14)))
        .frame(maxWidth: .infinity)
    }
}

// MARK: - °C / °F toggle

struct UnitToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 0) {
            label("°C", active: configuration.isOn) {
                if !configuration.isOn { configuration.isOn = true }
            }
            label("°F", active: !configuration.isOn) {
                if configuration.isOn { configuration.isOn = false }
            }
        }
        .background(RoundedRectangle(cornerRadius: 10).fill(Color.white.opacity(0.12)))
    }

    private func label(_ text: String, active: Bool, action: @escaping () -> Void) -> some View {
        Text(text)
            .font(.subheadline.bold())
            .foregroundColor(active ? .white : .white.opacity(0.4))
            .frame(width: 36, height: 32)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(active ? Color.white.opacity(0.28) : Color.clear)
            )
            .onTapGesture(perform: action)
    }
}
