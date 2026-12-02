import SwiftUI

struct RestaurantCard: View {
    let restaurant: Restaurant

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.md) {
            // Thumbnail
            ZStack {
                RoundedRectangle(cornerRadius: Radius.md)
                    .fill(Color.teSurface)
                    .frame(width: 80, height: 80)
                Image(systemName: cuisineIcon)
                    .font(.system(size: 28))
                    .foregroundStyle(Color.teAccent.opacity(0.7))
            }

            VStack(alignment: .leading, spacing: Spacing.xs) {
                // Name row
                HStack(alignment: .firstTextBaseline) {
                    Text(restaurant.name)
                        .font(.teHeadline)
                        .foregroundStyle(Color.tePrimary)
                        .lineLimit(1)
                    Spacer()
                    Text(restaurant.priceRange.symbol)
                        .font(.teCaption)
                        .foregroundStyle(Color.teSecondary)
                }

                // Terminal + gate
                HStack(spacing: 4) {
                    Image(systemName: "mappin.circle.fill")
                        .font(.caption2)
                        .foregroundStyle(Color.teAccent)
                    Text(restaurant.terminal)
                        .font(.teCallout)
                        .foregroundStyle(Color.teSecondary)
                        .lineLimit(1)
                }

                // Rating row
                HStack(spacing: Spacing.xs) {
                    StarRating(rating: restaurant.rating)
                    Text(String(format: "%.1f", restaurant.rating))
                        .font(.teCaption)
                        .foregroundStyle(Color.teSecondary)
                    Spacer()
                    openStatusBadge
                }

                // Tag chips
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 4) {
                        if restaurant.isLocalFavorite {
                            MiniTag(text: "Local Fave", color: .teAccent)
                        }
                        if restaurant.isCelebrityChef {
                            MiniTag(text: "Celebrity Chef", color: .purple)
                        }
                        if restaurant.isQuickBite {
                            MiniTag(text: "Quick", color: .teAccentGreen)
                        }
                        if restaurant.isMobileOrder {
                            MiniTag(text: "Mobile Order", color: .blue)
                        }
                        if let mins = restaurant.walkMinutesFromSecurity {
                            MiniTag(text: "\(mins) min walk", color: Color.teSecondary.opacity(0.3))
                        }
                    }
                }
            }
        }
        .padding(Spacing.md)
        .background(Color.teSurface)
        .clipShape(RoundedRectangle(cornerRadius: Radius.lg))
    }

    private var openStatusBadge: some View {
        HStack(spacing: 3) {
            Circle()
                .fill(restaurant.isOpenNow ? Color.teAccentGreen : Color.teAccentRed)
                .frame(width: 6, height: 6)
            Text(restaurant.isOpenNow ? "Open" : "Closed")
                .font(.teCaption)
                .foregroundStyle(restaurant.isOpenNow ? Color.teAccentGreen : Color.teAccentRed)
        }
    }

    private var cuisineIcon: String {
        let cuisine = restaurant.cuisine.lowercased()
        if cuisine.contains("bbq") || cuisine.contains("barbecue") { return "flame.fill" }
        if cuisine.contains("pizza") { return "circle.grid.3x3.fill" }
        if cuisine.contains("seafood") || cuisine.contains("fish") { return "fish.fill" }
        if cuisine.contains("coffee") || cuisine.contains("café") { return "cup.and.saucer.fill" }
        if cuisine.contains("burger") { return "circle.fill" }
        if cuisine.contains("sushi") || cuisine.contains("japanese") { return "leaf.fill" }
        if cuisine.contains("mexican") || cuisine.contains("cuban") { return "sun.max.fill" }
        if cuisine.contains("indian") { return "sparkles" }
        return "fork.knife"
    }
}

// MARK: - Supporting components

struct StarRating: View {
    let rating: Double
    var size: CGFloat = 10

    var body: some View {
        HStack(spacing: 1) {
            ForEach(0..<5) { i in
                Image(systemName: starName(for: i))
                    .font(.system(size: size))
                    .foregroundStyle(Color.teAccent)
            }
        }
    }

    private func starName(for index: Int) -> String {
        let threshold = Double(index) + 1
        if rating >= threshold { return "star.fill" }
        if rating >= threshold - 0.5 { return "star.leadinghalf.filled" }
        return "star"
    }
}

struct MiniTag: View {
    let text: String
    let color: Color

    var body: some View {
        Text(text)
            .font(.teCaption2)
            .foregroundStyle(color)
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .background(color.opacity(0.12))
            .clipShape(Capsule())
    }
}

struct FilterChip: View {
    let tag: FilterTag
    let isActive: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(tag.rawValue, systemImage: tag.icon)
                .font(.teCaption)
                .foregroundStyle(isActive ? .white : Color.tePrimary)
                .padding(.horizontal, Spacing.md)
                .padding(.vertical, Spacing.sm)
                .background(isActive ? Color.teAccent : Color.teSurface)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.2), value: isActive)
    }
}
