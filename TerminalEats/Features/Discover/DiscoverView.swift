import SwiftUI
import SwiftData

struct DiscoverView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var restaurants: [Restaurant]

    @State private var selectedAirport: Airport? = Airport.all.first(where: { $0.code == "ATL" })
    @State private var searchText = ""
    @State private var activeFilters: Set<FilterTag> = []
    @State private var selectedRestaurant: Restaurant? = nil
    @State private var showAirportPicker = false

    var filteredRestaurants: [Restaurant] {
        var list = restaurants.filter { $0.airportCode == selectedAirport?.code ?? "" }

        if !searchText.isEmpty {
            list = list.filter {
                $0.name.localizedCaseInsensitiveContains(searchText) ||
                $0.cuisine.localizedCaseInsensitiveContains(searchText) ||
                $0.cuisineTags.contains(where: { $0.localizedCaseInsensitiveContains(searchText) })
            }
        }

        for filter in activeFilters {
            switch filter {
            case .openNow:       list = list.filter { $0.isOpenNow }
            case .quickBite:     list = list.filter { $0.isQuickBite }
            case .localFavorite: list = list.filter { $0.isLocalFavorite }
            case .celebrityChef: list = list.filter { $0.isCelebrityChef }
            case .mobileOrder:   list = list.filter { $0.isMobileOrder }
            }
        }

        return list.sorted { $0.rating > $1.rating }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    airportHeaderView

                    filterChipRow
                        .padding(.horizontal, Spacing.base)
                        .padding(.top, Spacing.md)

                    if filteredRestaurants.isEmpty {
                        emptyState
                    } else {
                        // Featured pick — full-width hero card
                        if let top = filteredRestaurants.first, activeFilters.isEmpty, searchText.isEmpty {
                            featuredCard(top)
                                .padding(.horizontal, Spacing.base)
                                .padding(.top, Spacing.xl)
                        }

                        // Remaining list
                        LazyVStack(spacing: Spacing.md) {
                            ForEach(activeFilters.isEmpty && searchText.isEmpty
                                    ? Array(filteredRestaurants.dropFirst())
                                    : filteredRestaurants) { restaurant in
                                RestaurantCard(restaurant: restaurant)
                                    .onTapGesture { selectedRestaurant = restaurant }
                            }
                        }
                        .padding(.horizontal, Spacing.base)
                        .padding(.top, Spacing.base)
                        .padding(.bottom, Spacing.xxxl)
                    }
                }
            }
            .background(Color.teBackground)
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, prompt: "Search restaurants, cuisines…")
            .sheet(item: $selectedRestaurant) { r in
                RestaurantDetailView(restaurant: r)
            }
            .sheet(isPresented: $showAirportPicker) {
                AirportPickerView(selectedAirport: $selectedAirport)
            }
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("terminal eats")
                        .font(.teTitle2)
                        .foregroundStyle(Color.tePrimary)
                }
            }
        }
    }

    // MARK: - Airport header

    private var airportHeaderView: some View {
        Button(action: { showAirportPicker = true }) {
            HStack(spacing: Spacing.sm) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(selectedAirport?.city ?? "Select Airport")
                        .font(.teDisplay)
                        .foregroundStyle(Color.tePrimary)
                    if let airport = selectedAirport {
                        Text("\(airport.code) · \(airport.name)")
                            .font(.teCallout)
                            .foregroundStyle(Color.teSecondary)
                    }
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Image(systemName: "chevron.down.circle.fill")
                        .font(.system(size: 24))
                        .foregroundStyle(Color.teAccent)
                    if !filteredRestaurants.isEmpty {
                        Text("\(filteredRestaurants.count) spots")
                            .font(.teCaption)
                            .foregroundStyle(Color.teSecondary)
                    }
                }
            }
            .padding(Spacing.base)
            .background(Color.teSurface)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Filter chips

    private var filterChipRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: Spacing.sm) {
                ForEach(FilterTag.allCases, id: \.self) { tag in
                    FilterChip(tag: tag, isActive: activeFilters.contains(tag)) {
                        if activeFilters.contains(tag) {
                            activeFilters.remove(tag)
                        } else {
                            activeFilters.insert(tag)
                        }
                    }
                }
            }
            .padding(.horizontal, 2)
        }
    }

    // MARK: - Featured card

    private func featuredCard(_ restaurant: Restaurant) -> some View {
        Button(action: { selectedRestaurant = restaurant }) {
            VStack(alignment: .leading, spacing: 0) {
                ZStack(alignment: .bottomLeading) {
                    // Cuisine color hero tile
                    CuisineHeroTile(cuisine: restaurant.cuisine, height: 220)

                    // Gradient overlay
                    LinearGradient(
                        colors: [.clear, .black.opacity(0.75)],
                        startPoint: .center, endPoint: .bottom
                    )
                    .clipShape(RoundedRectangle(cornerRadius: Radius.lg))

                    // Text overlay
                    VStack(alignment: .leading, spacing: 6) {
                        Label("Editor's Pick", systemImage: "star.fill")
                            .font(.teCaption)
                            .foregroundStyle(.white)
                            .padding(.horizontal, Spacing.sm)
                            .padding(.vertical, 4)
                            .background(Color.teAccent)
                            .clipShape(Capsule())

                        Text(restaurant.name)
                            .font(.teTitle)
                            .foregroundStyle(.white)

                        Text("\(restaurant.terminal) · \(restaurant.cuisine)")
                            .font(.teCallout)
                            .foregroundStyle(.white.opacity(0.85))
                    }
                    .padding(Spacing.base)
                }
                .clipShape(RoundedRectangle(cornerRadius: Radius.lg))

                VStack(alignment: .leading, spacing: Spacing.xs) {
                    HStack {
                        StarRating(rating: restaurant.rating)
                        Text(String(format: "%.1f", restaurant.rating))
                            .font(.teCaption)
                            .foregroundStyle(Color.teSecondary)
                        Text("(\(restaurant.reviewCount.formatted()))")
                            .font(.teCaption)
                            .foregroundStyle(Color.teTertiary)
                        Spacer()
                        Text(restaurant.priceRange.symbol)
                            .font(.teCaption)
                            .foregroundStyle(Color.teSecondary)
                        if let mins = restaurant.walkMinutesFromSecurity {
                            Label("\(mins) min", systemImage: "figure.walk")
                                .font(.teCaption)
                                .foregroundStyle(Color.teSecondary)
                        }
                    }
                    .padding(.top, Spacing.sm)

                    if let note = restaurant.editorialNote {
                        Text(note)
                            .font(.teCallout)
                            .foregroundStyle(Color.teSecondary)
                            .lineLimit(2)
                    }
                }
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Empty state

    private var emptyState: some View {
        VStack(spacing: Spacing.md) {
            Image(systemName: "fork.knife.circle")
                .font(.system(size: 56))
                .foregroundStyle(Color.teTertiary)
            Text("No results")
                .font(.teTitle2)
                .foregroundStyle(Color.tePrimary)
            Text("Try a different airport or adjust filters.")
                .font(.teBody)
                .foregroundStyle(Color.teSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Spacing.xxxl)
    }
}

// MARK: - Filter Tags

enum FilterTag: String, CaseIterable {
    case openNow       = "Open Now"
    case quickBite     = "Quick Bite"
    case localFavorite = "Local Favorite"
    case celebrityChef = "Celebrity Chef"
    case mobileOrder   = "Mobile Order"

    var icon: String {
        switch self {
        case .openNow:        return "clock.fill"
        case .quickBite:      return "bolt.fill"
        case .localFavorite:  return "heart.fill"
        case .celebrityChef:  return "star.fill"
        case .mobileOrder:    return "iphone"
        }
    }
}
