import SwiftUI
import SwiftData

struct RestaurantDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    let restaurant: Restaurant

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // Hero
                    heroSection

                    // Core info
                    infoSection
                        .padding(.horizontal, Spacing.base)
                        .padding(.top, Spacing.xl)

                    // Editorial note
                    if let note = restaurant.editorialNote {
                        editorialSection(note)
                            .padding(.horizontal, Spacing.base)
                            .padding(.top, Spacing.xl)
                    }

                    // Tags
                    tagSection
                        .padding(.horizontal, Spacing.base)
                        .padding(.top, Spacing.xl)

                    // Hours
                    hoursSection
                        .padding(.horizontal, Spacing.base)
                        .padding(.top, Spacing.xl)
                        .padding(.bottom, Spacing.xxxl)
                }
            }
            .background(Color.teBackground)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                        .foregroundStyle(Color.teAccent)
                }
                ToolbarItem(placement: .primaryAction) {
                    Button(action: toggleFavorite) {
                        Image(systemName: restaurant.isFavorite ? "heart.fill" : "heart")
                            .foregroundStyle(restaurant.isFavorite ? Color.teAccentRed : Color.teSecondary)
                    }
                }
            }
        }
    }

    // MARK: - Sections

    private var heroSection: some View {
        ZStack(alignment: .bottomLeading) {
            Rectangle()
                .fill(Color.teSurface)
                .frame(maxWidth: .infinity)
                .frame(height: 240)

            LinearGradient(
                colors: [.clear, Color.teBackground.opacity(0.95)],
                startPoint: .center, endPoint: .bottom
            )

            VStack(alignment: .leading, spacing: Spacing.xs) {
                if restaurant.isCelebrityChef, let chef = restaurant.chefName {
                    Label("by \(chef)", systemImage: "star.fill")
                        .font(.teCaption)
                        .foregroundStyle(Color.teAccent)
                }
                Text(restaurant.name)
                    .font(.teDisplay)
                    .foregroundStyle(Color.tePrimary)
                Text(restaurant.cuisine)
                    .font(.teBody)
                    .foregroundStyle(Color.teSecondary)
            }
            .padding(Spacing.base)
        }
    }

    private var infoSection: some View {
        VStack(spacing: Spacing.md) {
            InfoRow(icon: "mappin.circle.fill", label: "Location",
                    value: "\(restaurant.terminal), \(restaurant.airportCode)",
                    color: .teAccent)

            if !restaurant.nearGates.isEmpty {
                InfoRow(icon: "airplane.arrival", label: "Near Gates",
                        value: restaurant.nearGates.joined(separator: ", "),
                        color: .teAccent)
            }

            if let mins = restaurant.walkMinutesFromSecurity {
                InfoRow(icon: "figure.walk", label: "From Security",
                        value: "\(mins) min walk",
                        color: .teAccentGreen)
            }

            InfoRow(icon: "dollarsign.circle.fill", label: "Price",
                    value: "\(restaurant.priceRange.symbol) · \(restaurant.priceRange.label)",
                    color: .teSecondary)

            HStack {
                InfoRow(icon: "star.fill", label: "Rating",
                        value: String(format: "%.1f / 5.0", restaurant.rating),
                        color: .teAccent)
                Spacer()
                openBadge
            }
        }
        .padding(Spacing.base)
        .background(Color.teSurface)
        .clipShape(RoundedRectangle(cornerRadius: Radius.lg))
    }

    private func editorialSection(_ note: String) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Label("The Word", systemImage: "quote.bubble.fill")
                .font(.teHeadline)
                .foregroundStyle(Color.tePrimary)
            Text(note)
                .font(.teBody)
                .foregroundStyle(Color.teSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(Spacing.base)
        .background(Color.teAccent.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: Radius.lg))
        .overlay(
            RoundedRectangle(cornerRadius: Radius.lg)
                .stroke(Color.teAccent.opacity(0.2), lineWidth: 1)
        )
    }

    private var tagSection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("Tags")
                .font(.teHeadline)
                .foregroundStyle(Color.tePrimary)
            FlowLayout(spacing: Spacing.sm) {
                ForEach(restaurant.cuisineTags, id: \.self) { tag in
                    MiniTag(text: tag, color: .teAccent)
                }
            }
        }
    }

    private var hoursSection: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text("Hours")
                .font(.teHeadline)
                .foregroundStyle(Color.tePrimary)
            if restaurant.openingHours.isEmpty {
                Text("Hours not available")
                    .font(.teBody)
                    .foregroundStyle(Color.teTertiary)
            } else {
                ForEach(restaurant.openingHours, id: \.dayIndex) { hours in
                    HStack {
                        Text(dayName(hours.dayIndex))
                            .font(.teBody)
                            .foregroundStyle(Color.tePrimary)
                            .frame(width: 90, alignment: .leading)
                        Text(String(format: "%d:%02d – %d:%02d",
                                    hours.openHour, hours.openMinute,
                                    hours.closeHour, hours.closeMinute))
                            .font(.teCallout)
                            .foregroundStyle(Color.teSecondary)
                    }
                }
            }
        }
        .padding(Spacing.base)
        .background(Color.teSurface)
        .clipShape(RoundedRectangle(cornerRadius: Radius.lg))
    }

    private var openBadge: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(restaurant.isOpenNow ? Color.teAccentGreen : Color.teAccentRed)
                .frame(width: 8, height: 8)
            Text(restaurant.isOpenNow ? "Open Now" : "Currently Closed")
                .font(.teCaption)
                .foregroundStyle(restaurant.isOpenNow ? Color.teAccentGreen : Color.teAccentRed)
        }
        .padding(.horizontal, Spacing.sm)
        .padding(.vertical, 4)
        .background((restaurant.isOpenNow ? Color.teAccentGreen : Color.teAccentRed).opacity(0.1))
        .clipShape(Capsule())
    }

    // MARK: - Helpers

    private func toggleFavorite() {
        restaurant.isFavorite.toggle()
        try? modelContext.save()
    }

    private func dayName(_ index: Int) -> String {
        ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"][safe: index] ?? "—"
    }
}

// MARK: - InfoRow

struct InfoRow: View {
    let icon: String
    let label: String
    let value: String
    let color: Color

    var body: some View {
        HStack(spacing: Spacing.md) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundStyle(color)
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.teCaption)
                    .foregroundStyle(Color.teTertiary)
                Text(value)
                    .font(.teBody)
                    .foregroundStyle(Color.tePrimary)
            }
        }
    }
}

// MARK: - FlowLayout

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = FlowResult(in: proposal.replacingUnspecifiedDimensions().width, subviews: subviews, spacing: spacing)
        return result.bounds
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = FlowResult(in: bounds.width, subviews: subviews, spacing: spacing)
        for (index, frame) in result.frames.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY),
                                  proposal: ProposedViewSize(frame.size))
        }
    }

    struct FlowResult {
        var bounds = CGSize.zero
        var frames = [CGRect]()

        init(in maxWidth: CGFloat, subviews: Subviews, spacing: CGFloat) {
            var x: CGFloat = 0
            var y: CGFloat = 0
            var rowHeight: CGFloat = 0

            for subview in subviews {
                let size = subview.sizeThatFits(.unspecified)
                if x + size.width > maxWidth, x > 0 {
                    x = 0; y += rowHeight + spacing; rowHeight = 0
                }
                frames.append(CGRect(origin: CGPoint(x: x, y: y), size: size))
                x += size.width + spacing
                rowHeight = max(rowHeight, size.height)
            }
            bounds = CGSize(width: maxWidth, height: y + rowHeight)
        }
    }
}

// MARK: - Array safe subscript

extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
