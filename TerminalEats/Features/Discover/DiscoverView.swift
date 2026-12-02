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
                $0.cuisine.localizedCaseInsensitiveContains(searchText)
            }
        }

        for filter in activeFilters {
            switch filter {
            case .openNow:      list = list.filter { $0.isOpenNow }
            case .quickBite:    list = list.filter { $0.isQuickBite }
            case .localFavorite: list = list.filter { $0.isLocalFavorite }
            case .celebrityChef: list = list.filter { $0.isCelebrityChef }
            case .mobileOrder:  list = list.filter { $0.isMobileOrder }
            }
        }

        return list.sorted { $0.rating > $1.rating }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // Airport selector header
                    airportHeaderView

                    // Filter chips
                    filterChipRow
                        .padding(.horizontal, Spacing.base)
                        .padding(.top, Spacing.md)

                    if filteredRestaurants.isEmpty {
                        emptyState
                    } else {
                        // Featured pick
                        if let top = filteredRestaurants.first, activeFilters.isEmpty, searchText.isEmpty {
                            featuredCard(top)
                                .padding(.horizontal, Spacing.base)
                                .padding(.top, Spacing.xl)
                        }

                        // Restaurant list
                        LazyVStack(spacing: Spacing.md) {
                            ForEach(filteredRestaurants.dropFirst(activeFilters.isEmpty && searchText.isEmpty ? 1 : 0)) { restaurant in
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

    // MARK: - Subviews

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
                Image(systemName: "chevron.down.circle.fill")
                    .font(.system(size: 24))
                    .foregroundStyle(Color.teAccent)
            }
            .padding(Spacing.base)
            .background(Color.teSurface)
        }
        .buttonStyle(.plain)
    }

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
        }
    }

    private func featuredCard(_ restaurant: Restaurant) -> some View {
        Button(action: { selectedRestaurant = restaurant }) {
            VStack(alignment: .leading, spacing: 0) {
                // Hero image placeholder
                ZStack(alignment: .bottomLeading) {
                    Rectangle()
                        .fill(Color.teSurface)
                        .frame(height: 200)
                        .clipShape(RoundedRectangle(cornerRadius: Radius.lg))
                    
                    LinearGradient(
                        colors: [.clear, .black.opacity(0.7)],
                        startPoint: .top, endPoint: .bottom
                    )
                    .clipShape(RoundedRectangle(cornerRadius: Radius.lg))

                    VStack(alignment: .leading, spacing: 4) {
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

                        Text(restaurant.terminal)
                            .font(.teCallout)
                            .foregroundStyle(.white.opacity(0.8))
                    }
                    .padding(Spacing.base)
                }

                HStack {
                    StarRating(rating: restaurant.rating)
                    Text("(\(restaurant.reviewCount.formatted()))")
                        .font(.teCaption)
                        .foregroundStyle(Color.teSecondary)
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
                        .padding(.top, 4)
                }
            }
        }
        .buttonStyle(.plain)
    }

    private var emptyState: some View {
        VStack(spacing: Spacing.md) {
            Image(systemName: "fork.knife.circle")
                .font(.system(size: 48))
                .foregroundStyle(Color.teTertiary)
            Text("No results")
                .font(.teTitle2)
                .foregroundStyle(Color.tePrimary)
            Text("Try adjusting your filters or search.")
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
