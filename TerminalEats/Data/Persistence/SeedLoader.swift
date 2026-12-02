import Foundation
import SwiftData

actor SeedLoader {
    static func loadIfNeeded(into modelContext: ModelContext) async throws {
        try loadSync(into: modelContext)
    }

    static func loadSync(into modelContext: ModelContext) throws {
        let descriptor = FetchDescriptor<Restaurant>()
        let count = (try? modelContext.fetchCount(descriptor)) ?? 0
        guard count == 0 else { return }

        guard let url = Bundle.main.url(forResource: "seed_restaurants", withExtension: "json") else {
            print("⚠️ seed_restaurants.json not found in bundle")
            return
        }
        let data = try Data(contentsOf: url)
        let seeds = try JSONDecoder().decode([SeedRestaurant].self, from: data)

        for seed in seeds {
            let r = Restaurant(
                id: seed.id,
                name: seed.name,
                airportCode: seed.airportCode,
                terminal: seed.terminal,
                nearGates: seed.nearGates,
                cuisine: seed.cuisine,
                cuisineTags: seed.cuisineTags,
                priceRange: PriceRange(rawValue: seed.priceRange) ?? .moderate,
                rating: seed.rating,
                reviewCount: seed.reviewCount,
                walkMinutesFromSecurity: seed.walkMinutesFromSecurity,
                latitude: seed.latitude,
                longitude: seed.longitude,
                openingHours: seed.openingHours,
                isMobileOrder: seed.isMobileOrder,
                isLocalFavorite: seed.isLocalFavorite,
                isCelebrityChef: seed.isCelebrityChef,
                isQuickBite: seed.isQuickBite,
                editorialNote: seed.editorialNote,
                chefName: seed.chefName
            )
            modelContext.insert(r)
        }
        try modelContext.save()
        print("✅ Seeded \(seeds.count) restaurants")
    }
}

// Decodable mirror (flat, matches JSON)
private struct SeedRestaurant: Decodable {
    let id: String
    let name: String
    let airportCode: String
    let terminal: String
    let nearGates: [String]
    let cuisine: String
    let cuisineTags: [String]
    let priceRange: Int
    let rating: Double
    let reviewCount: Int
    let walkMinutesFromSecurity: Int?
    let latitude: Double
    let longitude: Double
    let openingHours: [DayHours]
    let isMobileOrder: Bool
    let isLocalFavorite: Bool
    let isCelebrityChef: Bool
    let isQuickBite: Bool
    let editorialNote: String?
    let chefName: String?
}
