import SwiftUI

struct FavoritesView: View {
    @EnvironmentObject var viewModel: WeatherViewModel

    var body: some View {
        NavigationView {
            Group {
                if viewModel.favorites.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "star.slash")
                            .font(.system(size: 52))
                            .foregroundColor(.secondary)
                        Text("No Favourites")
                            .font(.title2.bold())
                        Text("Search for a city and tap ★ to save it here.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 32)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(viewModel.favorites) { city in
                            FavoriteRow(city: city) {
                                viewModel.selectedTab = 0
                                Task {
                                    await viewModel.fetchWeather(
                                        latitude: city.latitude,
                                        longitude: city.longitude,
                                        cityName: city.name
                                    )
                                }
                            }
                        }
                        .onDelete { viewModel.deleteFavorites(at: $0) }
                    }
                }
            }
            .navigationTitle("Favourites")
            .toolbar {
                if !viewModel.favorites.isEmpty {
                    EditButton()
                }
            }
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

// MARK: - Row

private struct FavoriteRow: View {
    let city: City
    let onSelect: () -> Void

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(city.name)
                    .font(.headline)
                Text([city.region, city.country].compactMap { $0 }.joined(separator: ", "))
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold))
                .foregroundColor(.secondary)
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onSelect)
    }
}
