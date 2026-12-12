import Foundation
import SwiftData
import CoreLocation

// MARK: - Restaurant

@Model
final class Restaurant {
    @Attribute(.unique) var id: String
    var name: String
    var airportCode: String
    var terminal: String
    var nearGates: [String]
    var cuisine: String
    var cuisineTags: [String]
    var priceRange: PriceRange
    var rating: Double
    var reviewCount: Int
    var walkMinutesFromSecurity: Int?
    var latitude: Double
    var longitude: Double
    var photoURLs: [String]
    var openingHours: [DayHours]
    var isMobileOrder: Bool
    var isLocalFavorite: Bool
    var isCelebrityChef: Bool
    var isQuickBite: Bool
    var editorialNote: String?
    var chefName: String?
    var lastConfirmedOpen: Date?
    var isFavorite: Bool

    init(
        id: String,
        name: String,
        airportCode: String,
        terminal: String,
        nearGates: [String] = [],
        cuisine: String,
        cuisineTags: [String] = [],
        priceRange: PriceRange,
        rating: Double,
        reviewCount: Int = 0,
        walkMinutesFromSecurity: Int? = nil,
        latitude: Double,
        longitude: Double,
        photoURLs: [String] = [],
        openingHours: [DayHours] = [],
        isMobileOrder: Bool = false,
        isLocalFavorite: Bool = false,
        isCelebrityChef: Bool = false,
        isQuickBite: Bool = false,
        editorialNote: String? = nil,
        chefName: String? = nil,
        lastConfirmedOpen: Date? = nil,
        isFavorite: Bool = false
    ) {
        self.id = id
        self.name = name
        self.airportCode = airportCode
        self.terminal = terminal
        self.nearGates = nearGates
        self.cuisine = cuisine
        self.cuisineTags = cuisineTags
        self.priceRange = priceRange
        self.rating = rating
        self.reviewCount = reviewCount
        self.walkMinutesFromSecurity = walkMinutesFromSecurity
        self.latitude = latitude
        self.longitude = longitude
        self.photoURLs = photoURLs
        self.openingHours = openingHours
        self.isMobileOrder = isMobileOrder
        self.isLocalFavorite = isLocalFavorite
        self.isCelebrityChef = isCelebrityChef
        self.isQuickBite = isQuickBite
        self.editorialNote = editorialNote
        self.chefName = chefName
        self.lastConfirmedOpen = lastConfirmedOpen
        self.isFavorite = isFavorite
    }

    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }

    var isOpenNow: Bool {
        let now = Date()
        // An unlisted weekday stays open so incomplete hours do not hide the spot.
        guard let weekday = Weekday.current(from: now),
              let todayHours = openingHours.first(where: { $0.dayIndex == weekday }) else { return true }
        return todayHours.isOpen(at: now)
    }
}

// MARK: - Supporting types

enum PriceRange: Int, Codable, CaseIterable {
    case budget = 1
    case moderate = 2
    case upscale = 3
    case fine = 4

    var symbol: String { String(repeating: "$", count: rawValue) }
    var label: String {
        switch self {
        case .budget:   return "Under $15"
        case .moderate: return "$15–30"
        case .upscale:  return "$30–60"
        case .fine:     return "$60+"
        }
    }
}

enum Weekday: Int, Codable, CaseIterable, Hashable {
    case sunday = 0
    case monday
    case tuesday
    case wednesday
    case thursday
    case friday
    case saturday

    var shortName: String {
        switch self {
        case .sunday: return "Sun"
        case .monday: return "Mon"
        case .tuesday: return "Tue"
        case .wednesday: return "Wed"
        case .thursday: return "Thu"
        case .friday: return "Fri"
        case .saturday: return "Sat"
        }
    }

    /// Calendar.weekday is 1...7 with Sunday first, so raw values are that index minus 1.
    /// Returns nil when the calendar's weekday falls outside Sunday...Saturday.
    static func current(from date: Date = Date(), calendar: Calendar = .current) -> Weekday? {
        Weekday(rawValue: calendar.component(.weekday, from: date) - 1)
    }
}

struct DayHours: Codable {
    var dayIndex: Weekday
    var openHour: Int
    var openMinute: Int
    var closeHour: Int
    var closeMinute: Int

    var isClosedAllDay: Bool {
        openHour == 0 && openMinute == 0 && closeHour == 0 && closeMinute == 0
    }

    func isOpen(at date: Date) -> Bool {
        if isClosedAllDay { return false }
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: date)
        let minute = calendar.component(.minute, from: date)
        let nowMinutes = hour * 60 + minute
        let openMinutes = openHour * 60 + openMinute
        let closeMinutes = closeHour * 60 + closeMinute
        return nowMinutes >= openMinutes && nowMinutes < closeMinutes
    }
}
