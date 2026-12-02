import SwiftUI
import SwiftData

struct FavoritesView: View {
    @Query(filter: #Predicate<Restaurant> { $0.isFavorite }) private var favorites: [Restaurant]
    @State private var selectedRestaurant: Restaurant? = nil

    var body: some View {
        NavigationStack {
            Group {
                if favorites.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        LazyVStack(spacing: Spacing.md) {
                            ForEach(favorites) { restaurant in
                                RestaurantCard(restaurant: restaurant)
                                    .onTapGesture { selectedRestaurant = restaurant }
                            }
                        }
                        .padding(Spacing.base)
                    }
                }
            }
            .background(Color.teBackground)
            .navigationTitle("Favorites")
            .sheet(item: $selectedRestaurant) { r in
                RestaurantDetailView(restaurant: r)
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: Spacing.md) {
            Image(systemName: "heart.slash")
                .font(.system(size: 48))
                .foregroundStyle(Color.teTertiary)
            Text("No favorites yet")
                .font(.teTitle2)
                .foregroundStyle(Color.tePrimary)
            Text("Heart a restaurant to save it here.")
                .font(.teBody)
                .foregroundStyle(Color.teSecondary)
        }
    }
}
