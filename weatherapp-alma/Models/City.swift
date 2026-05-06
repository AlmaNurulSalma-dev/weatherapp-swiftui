import Foundation

struct City: Codable, Identifiable {
    let id: UUID
    var name: String
    var country: String
    var region: String?
    var latitude: Double
    var longitude: Double
    var addedAt: Date

    init(name: String, country: String, region: String? = nil, latitude: Double, longitude: Double) {
        self.id = UUID()
        self.name = name
        self.country = country
        self.region = region
        self.latitude = latitude
        self.longitude = longitude
        self.addedAt = Date()
    }
}
