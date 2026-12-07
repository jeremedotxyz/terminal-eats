import SwiftUI

/// Generates a visually rich hero tile for a cuisine type.
/// No external assets required — everything is drawn with SwiftUI.
struct CuisineHeroTile: View {
    let cuisine: String
    var height: CGFloat = 160

    var palette: CuisinePalette { CuisinePalette.for(cuisine) }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Base gradient
                LinearGradient(
                    colors: [palette.top, palette.bottom],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                // Decorative circles
                Circle()
                    .fill(palette.accent.opacity(0.18))
                    .frame(width: geo.size.width * 0.6)
                    .offset(x: geo.size.width * 0.3, y: -geo.size.height * 0.2)

                Circle()
                    .fill(palette.accent.opacity(0.10))
                    .frame(width: geo.size.width * 0.4)
                    .offset(x: -geo.size.width * 0.2, y: geo.size.height * 0.3)

                // Large SF Symbol
                Image(systemName: palette.icon)
                    .font(.system(size: min(geo.size.height * 0.55, 90), weight: .light))
                    .foregroundStyle(palette.accent.opacity(0.22))
                    .offset(x: geo.size.width * 0.22, y: 0)

                // Smaller repeated symbol
                Image(systemName: palette.icon)
                    .font(.system(size: 28, weight: .light))
                    .foregroundStyle(palette.accent.opacity(0.14))
                    .offset(x: -geo.size.width * 0.28, y: -geo.size.height * 0.18)
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
        .clipShape(RoundedRectangle(cornerRadius: Radius.lg))
    }
}

// MARK: - Cuisine tile thumbnail (smaller card version)

struct CuisineThumbnail: View {
    let cuisine: String
    var size: CGFloat = 80

    var palette: CuisinePalette { CuisinePalette.for(cuisine) }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [palette.top, palette.bottom],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            Image(systemName: palette.icon)
                .font(.system(size: size * 0.38, weight: .light))
                .foregroundStyle(palette.accent.opacity(0.55))
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: Radius.md))
    }
}

// MARK: - Palette definitions

struct CuisinePalette {
    let top: Color
    let bottom: Color
    let accent: Color
    let icon: String

    static func `for`(_ cuisine: String) -> CuisinePalette {
        let c = cuisine.lowercased()
        if c.contains("bbq") || c.contains("barbecue") {
            return CuisinePalette(top: Color(red: 0.45, green: 0.15, blue: 0.05),
                                  bottom: Color(red: 0.25, green: 0.08, blue: 0.02),
                                  accent: .orange, icon: "flame.fill")
        }
        if c.contains("sushi") || c.contains("japanese") {
            return CuisinePalette(top: Color(red: 0.08, green: 0.18, blue: 0.30),
                                  bottom: Color(red: 0.04, green: 0.10, blue: 0.20),
                                  accent: .cyan, icon: "leaf.fill")
        }
        if c.contains("southern") || c.contains("soul") {
            return CuisinePalette(top: Color(red: 0.40, green: 0.25, blue: 0.08),
                                  bottom: Color(red: 0.22, green: 0.12, blue: 0.03),
                                  accent: .yellow, icon: "fork.knife")
        }
        if c.contains("mexican") || c.contains("tex-mex") {
            return CuisinePalette(top: Color(red: 0.45, green: 0.18, blue: 0.05),
                                  bottom: Color(red: 0.28, green: 0.08, blue: 0.02),
                                  accent: Color(red: 1.0, green: 0.72, blue: 0.0),
                                  icon: "sun.max.fill")
        }
        if c.contains("cuban") || c.contains("caribbean") || c.contains("haitian") {
            return CuisinePalette(top: Color(red: 0.08, green: 0.30, blue: 0.18),
                                  bottom: Color(red: 0.04, green: 0.15, blue: 0.08),
                                  accent: .green, icon: "cup.and.saucer.fill")
        }
        if c.contains("seafood") || c.contains("fish") || c.contains("cajun") {
            return CuisinePalette(top: Color(red: 0.04, green: 0.22, blue: 0.38),
                                  bottom: Color(red: 0.02, green: 0.12, blue: 0.24),
                                  accent: .teal, icon: "fish.fill")
        }
        if c.contains("pizza") || c.contains("italian") {
            return CuisinePalette(top: Color(red: 0.45, green: 0.10, blue: 0.10),
                                  bottom: Color(red: 0.28, green: 0.05, blue: 0.05),
                                  accent: .red, icon: "circle.grid.3x3.fill")
        }
        if c.contains("burger") || c.contains("american") {
            return CuisinePalette(top: Color(red: 0.18, green: 0.14, blue: 0.08),
                                  bottom: Color(red: 0.10, green: 0.08, blue: 0.04),
                                  accent: .orange, icon: "circle.fill")
        }
        if c.contains("coffee") || c.contains("café") || c.contains("cafe") {
            return CuisinePalette(top: Color(red: 0.22, green: 0.14, blue: 0.08),
                                  bottom: Color(red: 0.12, green: 0.07, blue: 0.03),
                                  accent: Color(red: 0.9, green: 0.72, blue: 0.5),
                                  icon: "cup.and.saucer.fill")
        }
        if c.contains("breakfast") || c.contains("brunch") {
            return CuisinePalette(top: Color(red: 0.45, green: 0.35, blue: 0.08),
                                  bottom: Color(red: 0.28, green: 0.20, blue: 0.03),
                                  accent: .yellow, icon: "sun.and.horizon.fill")
        }
        if c.contains("dim sum") || c.contains("chinese") || c.contains("cantonese") {
            return CuisinePalette(top: Color(red: 0.45, green: 0.08, blue: 0.08),
                                  bottom: Color(red: 0.28, green: 0.04, blue: 0.04),
                                  accent: .orange, icon: "circle.hexagonpath.fill")
        }
        if c.contains("indian") {
            return CuisinePalette(top: Color(red: 0.45, green: 0.25, blue: 0.00),
                                  bottom: Color(red: 0.28, green: 0.12, blue: 0.00),
                                  accent: .orange, icon: "sparkles")
        }
        if c.contains("poke") || c.contains("hawaiian") {
            return CuisinePalette(top: Color(red: 0.04, green: 0.28, blue: 0.38),
                                  bottom: Color(red: 0.02, green: 0.14, blue: 0.22),
                                  accent: .cyan, icon: "water.waves")
        }
        if c.contains("farm") || c.contains("vegetarian") || c.contains("native") {
            return CuisinePalette(top: Color(red: 0.08, green: 0.28, blue: 0.12),
                                  bottom: Color(red: 0.04, green: 0.15, blue: 0.06),
                                  accent: .green, icon: "leaf.fill")
        }
        if c.contains("cocktail") || c.contains("bar") || c.contains("gastropub") {
            return CuisinePalette(top: Color(red: 0.14, green: 0.08, blue: 0.28),
                                  bottom: Color(red: 0.07, green: 0.04, blue: 0.16),
                                  accent: .purple, icon: "wineglass.fill")
        }
        if c.contains("vietnamese") {
            return CuisinePalette(top: Color(red: 0.08, green: 0.25, blue: 0.14),
                                  bottom: Color(red: 0.04, green: 0.14, blue: 0.07),
                                  accent: .mint, icon: "leaf.fill")
        }
        // Default
        return CuisinePalette(top: Color(red: 0.14, green: 0.14, blue: 0.18),
                              bottom: Color(red: 0.08, green: 0.08, blue: 0.10),
                              accent: .white, icon: "fork.knife")
    }
}
