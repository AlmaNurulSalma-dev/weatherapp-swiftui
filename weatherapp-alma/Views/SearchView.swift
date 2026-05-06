import SwiftUI

struct SearchView: View {
    @EnvironmentObject var viewModel: WeatherViewModel
    @State private var searchText = ""
    @State private var searchTask: Task<Void, Never>?

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                searchBar
                List {
                    if searchText.isEmpty {
                        Section {
                            Button {
                                viewModel.requestCurrentLocation()
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: "location.fill")
                                        .foregroundColor(.blue)
                                        .frame(width: 28)
                                    Text("Use My Location")
                                        .font(.body.weight(.medium))
                                        .foregroundColor(.primary)
                                }
                            }
                        }
                    }

                    if viewModel.isSearching {
                        HStack {
                            Spacer()
                            ProgressView()
                            Spacer()
                        }
                        .listRowBackground(Color.clear)
                    } else if !viewModel.searchResults.isEmpty {
                        Section("Results") {
                            ForEach(viewModel.searchResults) { result in
                                SearchResultRow(
                                    result: result,
                                    isFavorited: viewModel.isFavorited(result),
                                    onSelect: { select(result) },
                                    onStar: { viewModel.toggleFavorite(result) }
                                )
                            }
                        }
                    } else if !searchText.isEmpty && !viewModel.isSearching {
                        VStack(spacing: 12) {
                            Image(systemName: "magnifyingglass")
                                .font(.largeTitle)
                                .foregroundColor(.secondary)
                            Text("No results for \"\(searchText)\"")
                                .foregroundColor(.secondary)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 32)
                        .listRowBackground(Color.clear)
                    }
                }
                .listStyle(InsetGroupedListStyle())
            }
            .navigationTitle("Search")
        }
        .navigationViewStyle(StackNavigationViewStyle())
        .onChange(of: searchText) { newValue in
            searchTask?.cancel()
            searchTask = Task {
                try? await Task.sleep(nanoseconds: 380_000_000)
                guard !Task.isCancelled else { return }
                await viewModel.searchCities(newValue)
            }
        }
        .overlay {
            if let error = viewModel.errorMessage, searchText.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.largeTitle)
                        .foregroundColor(.orange)
                    Text(error)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.secondary)
                }
                .padding()
            }
        }
    }

    private var searchBar: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            TextField("City name…", text: $searchText)
                .autocapitalization(.words)
                .disableAutocorrection(true)
            if !searchText.isEmpty {
                Button {
                    searchText = ""
                    viewModel.searchResults = []
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(10)
        .background(Color(UIColor.systemGray6))
        .cornerRadius(10)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }

    private func select(_ r: GeocodingResult) {
        viewModel.selectedTab = 0
        Task {
            await viewModel.fetchWeather(
                latitude: r.latitude, longitude: r.longitude, cityName: r.name
            )
        }
    }
}

// MARK: - Row

private struct SearchResultRow: View {
    let result: GeocodingResult
    let isFavorited: Bool
    let onSelect: () -> Void
    let onStar: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 3) {
                Text(result.name)
                    .font(.body.weight(.medium))
                Text(result.displayName)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
            Button(action: onStar) {
                Image(systemName: isFavorited ? "star.fill" : "star")
                    .foregroundColor(isFavorited ? .yellow : .secondary)
                    .font(.body)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onSelect)
    }
}
