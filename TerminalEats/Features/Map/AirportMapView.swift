import SwiftUI
import MapKit
import SwiftData

struct AirportMapView: View {
    @Query private var restaurants: [Restaurant]
    @State private var selectedAirport: Airport? = Airport.all.first(where: { $0.code == "ATL" })
    @State private var selectedRestaurant: Restaurant? = nil
    @State private var cameraPosition: MapCameraPosition = .automatic

    var airportRestaurants: [Restaurant] {
        restaurants.filter { $0.airportCode == selectedAirport?.code ?? "" }
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                Map(position: $cameraPosition) {
                    ForEach(airportRestaurants) { restaurant in
                        Annotation(restaurant.name, coordinate: restaurant.coordinate) {
                            RestaurantMapPin(restaurant: restaurant, isSelected: selectedRestaurant?.id == restaurant.id)
                                .onTapGesture { selectedRestaurant = restaurant }
                        }
                    }
                }
                .mapStyle(.standard(elevation: .realistic))
                .ignoresSafeArea(edges: .top)

                // Bottom sheet for selected restaurant
                if let r = selectedRestaurant {
                    RestaurantMapCard(restaurant: r) {
                        selectedRestaurant = nil
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .navigationTitle("Map")
            .navigationBarTitleDisplayMode(.inline)
            .onChange(of: selectedAirport) { _, airport in
                if let airport {
                    cameraPosition = .region(MKCoordinateRegion(
                        center: airport.coordinate,
                        span: MKCoordinateSpan(latitudeDelta: 0.02, longitudeDelta: 0.02)
                    ))
                }
            }
        }
        .animation(.spring(response: 0.3), value: selectedRestaurant?.id)
    }
}

struct RestaurantMapPin: View {
    let restaurant: Restaurant
    let isSelected: Bool

    var body: some View {
        VStack(spacing: 0) {
            ZStack {
                Circle()
                    .fill(isSelected ? Color.teAccent : Color.teSurface)
                    .frame(width: isSelected ? 44 : 36, height: isSelected ? 44 : 36)
                    .shadow(color: .black.opacity(0.2), radius: 4)
                Image(systemName: "fork.knife")
                    .font(.system(size: isSelected ? 16 : 13))
                    .foregroundStyle(isSelected ? .white : Color.tePrimary)
            }
            Triangle()
                .fill(isSelected ? Color.teAccent : Color.teSurface)
                .frame(width: 10, height: 6)
        }
        .animation(.spring(response: 0.2), value: isSelected)
    }
}

struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        Path { p in
            p.move(to: CGPoint(x: rect.midX, y: rect.maxY))
            p.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
            p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
            p.closeSubpath()
        }
    }
}

struct RestaurantMapCard: View {
    let restaurant: Restaurant
    let onDismiss: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(restaurant.name)
                        .font(.teTitle2)
                        .foregroundStyle(Color.tePrimary)
                    Text("\(restaurant.terminal) · \(restaurant.cuisine)")
                        .font(.teCallout)
                        .foregroundStyle(Color.teSecondary)
                }
                Spacer()
                Button(action: onDismiss) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 24))
                        .foregroundStyle(Color.teTertiary)
                }
            }
            HStack(spacing: Spacing.md) {
                StarRating(rating: restaurant.rating)
                Text(String(format: "%.1f", restaurant.rating))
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
        }
        .padding(Spacing.base)
        .background(Color.teSurface)
        .clipShape(RoundedRectangle(cornerRadius: Radius.xl))
        .shadow(color: .black.opacity(0.15), radius: 20, y: -4)
        .padding(Spacing.base)
    }
}
