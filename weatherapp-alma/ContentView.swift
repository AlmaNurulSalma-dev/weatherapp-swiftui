import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = WeatherViewModel()

    var body: some View {
        TabView(selection: $viewModel.selectedTab) {
            WeatherTab()
                .tabItem { Label("Weather", systemImage: "cloud.sun.fill") }
                .tag(0)
            SearchView()
                .tabItem { Label("Search", systemImage: "magnifyingglass") }
                .tag(1)
            FavoritesView()
                .tabItem { Label("Favourites", systemImage: "star.fill") }
                .tag(2)
        }
        .environmentObject(viewModel)
    }
}

// MARK: - Weather tab

private struct WeatherTab: View {
    @EnvironmentObject var viewModel: WeatherViewModel

    var body: some View {
        ZStack {
            if viewModel.isLoading {
                loadingView
                    .transition(.opacity)
            } else if let w = viewModel.currentWeather {
                let cond = WeatherCondition.from(code: w.weatherCode, isDay: w.isDay)
                WeatherBackground(condition: cond)
                    .ignoresSafeArea()
                    .transition(.opacity)
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        CurrentWeatherView(weather: w, condition: cond)
                        ForecastView(forecast: viewModel.forecast, condition: cond)
                    }
                }
                .transition(.opacity)
            } else {
                placeholderView
                    .transition(.opacity)
            }
        }
        .overlay(alignment: .bottom) {
            if let error = viewModel.errorMessage {
                errorBanner(error)
                    .padding(.bottom, 84)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
    }

    private var loadingView: some View {
        ZStack {
            Color(hue: 0.58, saturation: 0.50, brightness: 0.85).ignoresSafeArea()
            VStack(spacing: 16) {
                ProgressView().scaleEffect(1.5).accentColor(.white)
                Text("Loading weather…").font(.headline).foregroundColor(.white)
            }
        }
    }

    private var placeholderView: some View {
        ZStack {
            LinearGradient(
                colors: [Color(hue: 0.58, saturation: 0.55, brightness: 0.88),
                         Color(hue: 0.62, saturation: 0.45, brightness: 0.65)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            VStack(spacing: 24) {
                Image(systemName: "cloud.sun.fill")
                    .font(.system(size: 88))
                    .foregroundColor(.yellow)
                    .shadow(color: .black.opacity(0.2), radius: 8, x: 0, y: 4)
                Text("WeatherMate")
                    .font(.largeTitle.bold())
                    .foregroundColor(.white)
                Text("Search for a city or pick a\nfavourite to see the weather.")
                    .font(.subheadline)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.white.opacity(0.82))
                    .padding(.horizontal, 44)
                Button {
                    viewModel.requestCurrentLocation()
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "location.fill")
                        Text("Use My Location")
                            .font(.subheadline.bold())
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(Capsule().fill(Color.white.opacity(0.20)))
                }
                .padding(.top, 8)
            }
        }
    }

    private func errorBanner(_ message: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill").foregroundColor(.orange)
            Text(message).font(.subheadline).lineLimit(2)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(UIColor.secondarySystemBackground).opacity(0.95))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .padding(.horizontal, 24)
    }
}
