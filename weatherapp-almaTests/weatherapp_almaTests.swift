import XCTest
@testable import weatherapp_alma

@MainActor
final class weatherapp_almaTests: XCTestCase {

    var viewModel: WeatherViewModel!

    override func setUp() {
        super.setUp()
        viewModel = WeatherViewModel()
    }

    // MARK: - Temperature formatting

    func testCelsiusFormattedZero() {
        viewModel.isCelsius = true
        XCTAssertEqual(viewModel.formatted(0), "0°C")
    }

    func testCelsiusFormattedBoiling() {
        viewModel.isCelsius = true
        XCTAssertEqual(viewModel.formatted(100), "100°C")
    }

    func testCelsiusFormattedNegative() {
        viewModel.isCelsius = true
        XCTAssertEqual(viewModel.formatted(-40), "-40°C")
    }

    func testFahrenheitFreezingPoint() {
        viewModel.isCelsius = false
        XCTAssertEqual(viewModel.formattedValue(0), 32)
    }

    func testFahrenheitBoilingPoint() {
        viewModel.isCelsius = false
        XCTAssertEqual(viewModel.formattedValue(100), 212)
    }

    func testFahrenheitDoubleCrossover() {
        viewModel.isCelsius = false
        XCTAssertEqual(viewModel.formattedValue(-40), -40)
    }

    func testFahrenheitLabelSuffix() {
        viewModel.isCelsius = false
        XCTAssertTrue(viewModel.formatted(20).hasSuffix("°F"))
    }

    // MARK: - Favorites

    func testToggleFavoriteAdds() {
        let result = GeocodingResult(id: 1, name: "Jakarta", latitude: -6.2, longitude: 106.8,
                                     country: "Indonesia", admin1: "DKI Jakarta")
        viewModel.toggleFavorite(result)
        XCTAssertEqual(viewModel.favorites.count, 1)
        XCTAssertEqual(viewModel.favorites.first?.name, "Jakarta")
    }

    func testToggleFavoriteRemoves() {
        let result = GeocodingResult(id: 1, name: "Jakarta", latitude: -6.2, longitude: 106.8,
                                     country: "Indonesia", admin1: nil)
        viewModel.toggleFavorite(result)
        viewModel.toggleFavorite(result)
        XCTAssertTrue(viewModel.favorites.isEmpty)
    }

    func testIsFavoritedTrue() {
        let result = GeocodingResult(id: 1, name: "Tokyo", latitude: 35.7, longitude: 139.7,
                                     country: "Japan", admin1: "Tokyo")
        viewModel.toggleFavorite(result)
        XCTAssertTrue(viewModel.isFavorited(result))
    }

    func testIsFavoritedFalse() {
        let result = GeocodingResult(id: 1, name: "Tokyo", latitude: 35.7, longitude: 139.7,
                                     country: "Japan", admin1: nil)
        XCTAssertFalse(viewModel.isFavorited(result))
    }

    func testDeleteFavorites() {
        let r1 = GeocodingResult(id: 1, name: "Paris", latitude: 48.8, longitude: 2.3,
                                  country: "France", admin1: nil)
        let r2 = GeocodingResult(id: 2, name: "Rome", latitude: 41.9, longitude: 12.5,
                                  country: "Italy", admin1: nil)
        viewModel.toggleFavorite(r1)
        viewModel.toggleFavorite(r2)
        viewModel.deleteFavorites(at: IndexSet(integer: 0))
        XCTAssertEqual(viewModel.favorites.count, 1)
    }

    // MARK: - WeatherCondition mapping

    func testClearDayCode0() {
        XCTAssertEqual(WeatherCondition.from(code: 0, isDay: true), .clearDay)
    }

    func testClearNightCode0() {
        XCTAssertEqual(WeatherCondition.from(code: 0, isDay: false), .clearNight)
    }

    func testRainCode61() {
        XCTAssertEqual(WeatherCondition.from(code: 61, isDay: true), .rain)
    }

    func testSnowCode71() {
        XCTAssertEqual(WeatherCondition.from(code: 71, isDay: true), .snow)
    }

    func testThunderstormCode95() {
        XCTAssertEqual(WeatherCondition.from(code: 95, isDay: true), .thunderstorm)
    }

    func testUnknownCodeDefaultsToDay() {
        XCTAssertEqual(WeatherCondition.from(code: 999, isDay: true), .clearDay)
    }

    // MARK: - GeocodingResult displayName

    func testDisplayNameWithRegion() {
        let result = GeocodingResult(id: 1, name: "Jakarta", latitude: -6.2, longitude: 106.8,
                                     country: "Indonesia", admin1: "DKI Jakarta")
        XCTAssertEqual(result.displayName, "Jakarta, DKI Jakarta, Indonesia")
    }

    func testDisplayNameWithoutRegion() {
        let result = GeocodingResult(id: 2, name: "Singapore", latitude: 1.3, longitude: 103.8,
                                     country: "Singapore", admin1: nil)
        XCTAssertEqual(result.displayName, "Singapore, Singapore")
    }
}
