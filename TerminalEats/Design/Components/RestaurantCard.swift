import SwiftUI

struct RestaurantCard: View {
    let restaurant: Restaurant

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.md) {
            // Cuisine thumbnail — no missing asset issues
            CuisineThumbnail(cuisine: restaurant.cuisine, size: 84)

            VStack(alignment: .leading, spacing: Spacing.xs) {
                // Name + price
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

                // Terminal
                HStack(spacing: 4) {
                    Image(systemName: "mappin.circle.fill")
                        .font(.caption2)
                        .foregroundStyle(Color.teAccent)
                    Text(restaurant.terminal)
                        .font(.teCallout)
                        .foregroundStyle(Color.teSecondary)
                        .lineLimit(1)
                }

                // Rating + open status
                HStack(spacing: Spacing.xs) {
                    StarRating(rating: restaurant.rating)
                    Text(String(format: "%.1f", restaurant.rating))
                        .font(.teCaption)
                        .foregroundStyle(Color.teSecondary)
                    Spacer()
                    openStatusBadge
                }

                // Editorial note preview
                if let note = restaurant.editorialNote {
                    Text(note)
                        .font(.teCaption)
                        .foregroundStyle(Color.teTertiary)
                        .lineLimit(2)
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
                            MiniTag(text: "\(mins) min walk", color: Color.teSecondary.opacity(0.6))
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
