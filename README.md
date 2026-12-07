<div align="center">

<img src="docs/assets/social-preview.png" alt="terminal eats" width="100%" />

# terminal eats

**The best places to eat in US domestic airports.**
Because airport food should not be a punishment.

<img src="https://skillicons.dev/icons?i=swift,apple" alt="Swift + Apple" />

[![Swift](https://img.shields.io/badge/Swift-5.9+-F05138?style=for-the-badge&logo=swift&logoColor=white)](https://swift.org)
[![iOS](https://img.shields.io/badge/iOS-17%2B-000000?style=for-the-badge&logo=apple&logoColor=white)](https://developer.apple.com/ios/)
[![SwiftUI](https://img.shields.io/badge/SwiftUI-native-0A84FF?style=for-the-badge&logo=apple&logoColor=white)](https://developer.apple.com/xcode/swiftui/)
[![License](https://img.shields.io/badge/license-MIT-blue?style=for-the-badge)](LICENSE)

**12 airports · 236 spots · zero api keys**

**[Airports](#airports)** · **[Features](#features)** · **[Architecture](#architecture)** · **[Getting Started](#getting-started)** · **[Contributing](#contributing)**

</div>

---

## What it is

Terminal Eats surfaces the best food in US domestic airports — curated editorial picks, not an aggregated pile of mediocre chain listings. It knows your terminal, estimates your walk time, and filters by your layover window so you're not Googling "good food ORD" with 45 minutes to spare.

The app covers **12 major domestic airports** at launch with editorial-quality picks — local institutions, celebrity chef spots, and hidden gems — not the same Chili's you can find at every gate.

---

## Airports

| Code | City | Highlight |
|------|------|-----------|
| ATL | Atlanta | One Flew South — the best airport restaurant in America |
| ORD | Chicago O'Hare | Tortas Frontera by Rick Bayless |
| DEN | Denver | Root Down, Tocabe (Native American fast-casual) |
| SEA | Seattle | Beecher's Handmade Cheese mac & cheese |
| SFO | San Francisco | Koi Palace Express dim sum |
| JFK | New York | Uptown Brasserie by Marcus Samuelsson |
| LAX | Los Angeles | Border Grill by Milliken + Feniger |
| MIA | Miami | Café Versailles Cuban coffee + pastelitos |
| BOS | Boston | Legal Sea Foods chowder and lobster |
| DFW | Dallas | The Salt Lick BBQ |
| ONT | Ontario | Brewery X, Topgolf Swing Suite |
| PDX | Portland | Screen Door, Blue Star Donuts, Stumptown Coffee |

---

## Features

- **Curated picks** — editorial notes on every restaurant, not algorithm slop
- **Layover timer** — set your connection time, see only what's reachable
- **Gate proximity** — walk time from security, not useless mileage estimates
- **Terminal re-security warnings** — JFK and LAX will ruin your connection if you don't know
- **Open Now filter** — real hours, not "usually open" guesses
- **Local Favorite / Celebrity Chef / Quick Bite tags** — scan at a glance
- **Favorites sync** — heart spots across trips; persisted with SwiftData + iCloud
- **MapKit integration** — tap a pin, get the bottom sheet, go eat

---

## Architecture

```
TerminalEats/
├── Features/
│   ├── Discover/          Airport selector + restaurant list + filter chips
│   ├── Map/               MapKit native Map + annotation pins + bottom sheet
│   ├── Detail/            Full restaurant sheet — editorial note, hours, tags
│   ├── Favorites/         SwiftData @Query filtered to isFavorite
│   └── MyFlight/          Layover timer → reachability filter
├── Domain/
│   ├── Models/            Restaurant (SwiftData @Model), Airport, DayHours
│   └── Services/          SeedLoader actor
├── Data/
│   ├── Network/           Google Places, Yelp (future enrichment)
│   └── Persistence/       SwiftData container + JSON seed loader
└── Design/
    ├── Components/        RestaurantCard, CuisineHeroTile, FilterChip, StarRating, MiniTag
    └── Tokens/            Colors, Typography, Spacing, Radius
```

**Key choices:**
- `@Observable` macro over `ObservableObject` — no `@Published` boilerplate
- `SwiftData` for persistence — `@Model`, `@Query`, iCloud sync built-in
- `NavigationStack` + `NavigationPath` — deep-link to any restaurant via URL
- `MapKit` native Map struct (iOS 17+) — free, private, no Google SDK
- Bundled JSON seed — zero API calls on first launch; 12 airports × ~20 spots (236 restaurants)

---

## Getting Started

**Requirements:** Xcode 15+, iOS 17+ target, macOS Sonoma or later.

```bash
git clone https://github.com/jeremedotxyz/terminal-eats.git
cd terminal-eats
open TerminalEats.xcodeproj
```

Run on a simulator or device. The bundled seed data loads automatically on first launch — no API key required to explore the app.

### Optional: Google Places enrichment

For live ratings, photos, and hours, add your Google Places API (New) key to `Config.xcconfig`:

```
GOOGLE_PLACES_API_KEY = your_key_here
```

The app works fully without it using the bundled seed.

---

## Data Strategy

No single open API covers airport-specific, terminal-aware restaurant listings. Terminal Eats uses a layered approach:

| Layer | Source | Role |
|-------|--------|------|
| Bundled seed | `seed_restaurants.json` | Covers 90% of users, zero API calls |
| Live enrichment | Google Places API (New) | Current hours, photos, live ratings |
| Crowdsource | CloudKit | "Still open?" user confirmations |
| Editorial | Curated by hand | The picks that make it worth using |

---

## Contributing

Adding a restaurant or airport? See [CONTRIBUTING.md](CONTRIBUTING.md).

The editorial bar is intentional — only spots worth going out of your way for. No chain submissions unless the airport location is genuinely exceptional.

---

## License

MIT. See [LICENSE](LICENSE).
