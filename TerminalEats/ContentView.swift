import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            DiscoverView()
                .tabItem {
                    Label("Discover", systemImage: "fork.knife")
                }
            AirportMapView()
                .tabItem {
                    Label("Map", systemImage: "map")
                }
            FavoritesView()
                .tabItem {
                    Label("Favorites", systemImage: "heart.fill")
                }
            MyFlightView()
                .tabItem {
                    Label("My Flight", systemImage: "airplane")
                }
        }
        .tint(.teAccent)
    }
}
