import SwiftUI
import SwiftData

struct MyFlightView: View {
    @Query private var restaurants: [Restaurant]

    @State private var flightNumber = ""
    @State private var departingGate = ""
    @State private var layoverMinutes = 90
    @State private var selectedAirport: Airport? = Airport.all.first(where: { $0.code == "ATL" })
    @State private var showAirportPicker = false
    @State private var selectedRestaurant: Restaurant? = nil
    @State private var showResults = false

    // MARK: - Time budget (minutes)

    private let deplaneMinutes = 10
    private let boardingBufferMinutes = 20
    private let resecurityMinutes = 15
    private let quickBiteMealMinutes = 15
    private let sitDownMealMinutes = 40
    private let defaultWalkMinutes = 8

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.xl) {
                    // Flight context card
                    flightInputCard

                    if showResults {
                        layoverResultsSection
                    }
                }
                .padding(Spacing.base)
            }
            .background(Color.teBackground)
            .navigationTitle("My Flight")
            .sheet(isPresented: $showAirportPicker) {
                AirportPickerView(selectedAirport: $selectedAirport)
            }
            .sheet(item: $selectedRestaurant) { r in
                RestaurantDetailView(restaurant: r)
            }
        }
    }

    // MARK: - Reachability model

    /// Best-effort terminal match for the typed gate ("B22" -> Concourse B).
    /// Returns nil when the gate doesn't map cleanly — never guesses.
    private var departureTerminal: TerminalInfo? {
        guard let airport = selectedAirport else { return nil }
        let gate = departingGate
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .uppercased()
        guard !gate.isEmpty else { return nil }
        // Exact short-name prefix first ("B22" -> B, "T2" -> Terminal 2)
        if let match = airport.terminals.first(where: { gate.hasPrefix($0.shortName.uppercased()) }) {
            return match
        }
        // Single-letter concourse/terminal ("E8" -> Concourse E)
        let firstLetter = String(gate.prefix(1))
        return airport.terminals.first(where: {
            $0.name.localizedCaseInsensitiveContains("concourse \(firstLetter)") ||
            $0.name.localizedCaseInsensitiveContains("terminal \(firstLetter)")
        })
    }

    /// Total minutes a stop at this restaurant costs:
    /// deplane + walk there + meal + walk back + boarding buffer
    /// (+ re-security penalty when the terminals aren't connected airside).
    private func minutesNeeded(for restaurant: Restaurant) -> Int {
        let walk = restaurant.walkMinutesFromSecurity ?? defaultWalkMinutes
        let meal = restaurant.isQuickBite ? quickBiteMealMinutes : sitDownMealMinutes
        var total = deplaneMinutes + walk + meal + walk + boardingBufferMinutes
        if needsResecurity(for: restaurant) { total += resecurityMinutes }
        return total
    }

    private func needsResecurity(for restaurant: Restaurant) -> Bool {
        guard let airport = selectedAirport,
              !airport.hasConnectedTerminals,
              let departure = departureTerminal else { return false }
        return restaurant.terminal != departure.name
    }

    private func isSameTerminal(_ restaurant: Restaurant) -> Bool {
        departureTerminal?.name == restaurant.terminal
    }

    private func isAtGate(_ restaurant: Restaurant) -> Bool {
        let gate = departingGate.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        guard !gate.isEmpty else { return false }
        return restaurant.nearGates.contains { $0.uppercased() == gate }
    }

    private struct ReachableSpot {
        let restaurant: Restaurant
        let needed: Int
        let spare: Int
    }

    /// Open-now spots at the selected airport that fit the layover,
    /// same-terminal first, then quickest, then best rated.
    private var reachableSpots: [ReachableSpot] {
        guard let airport = selectedAirport else { return [] }
        return restaurants
            .filter { $0.airportCode == airport.code && $0.isOpenNow }
            .compactMap { r in
                let needed = minutesNeeded(for: r)
                let spare = layoverMinutes - needed
                guard spare >= 0 else { return nil }
                return ReachableSpot(restaurant: r, needed: needed, spare: spare)
            }
            .sorted {
                let same0 = isSameTerminal($0.restaurant)
                let same1 = isSameTerminal($1.restaurant)
                if same0 != same1 { return same0 }
                if $0.needed != $1.needed { return $0.needed < $1.needed }
                return $0.restaurant.rating > $1.restaurant.rating
            }
    }

    private var notFittingCount: Int {
        guard let airport = selectedAirport else { return 0 }
        let open = restaurants.filter { $0.airportCode == airport.code && $0.isOpenNow }.count
        return max(0, open - reachableSpots.count)
    }

    // MARK: - Sections

    private var flightInputCard: some View {
        VStack(alignment: .leading, spacing: Spacing.base) {
            Text("Your layover")
                .font(.teTitle2)
                .foregroundStyle(Color.tePrimary)

            VStack(spacing: Spacing.md) {
                airportSelectorRow

                HStack(spacing: Spacing.md) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Flight").font(.teCaption).foregroundStyle(Color.teTertiary)
                        TextField("e.g. AA1234", text: $flightNumber)
                            .font(.teBody)
                            .textFieldStyle(.plain)
                            .textInputAutocapitalization(.characters)
                            .autocorrectionDisabled()
                            .padding(Spacing.sm)
                            .background(Color.teBackground)
                            .clipShape(RoundedRectangle(cornerRadius: Radius.sm))
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Gate").font(.teCaption).foregroundStyle(Color.teTertiary)
                        TextField("e.g. B22", text: $departingGate)
                            .font(.teBody)
                            .textFieldStyle(.plain)
                            .textInputAutocapitalization(.characters)
                            .autocorrectionDisabled()
                            .padding(Spacing.sm)
                            .background(Color.teBackground)
                            .clipShape(RoundedRectangle(cornerRadius: Radius.sm))
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text("Layover time")
                        .font(.teCaption)
                        .foregroundStyle(Color.teTertiary)
                    HStack {
                        Text("\(layoverMinutes) min")
                            .font(.teHeadline)
                            .foregroundStyle(layoverColor)
                            .frame(width: 72, alignment: .leading)
                        Slider(value: Binding(
                            get: { Double(layoverMinutes) },
                            set: { layoverMinutes = Int($0) }
                        ), in: 20...240, step: 5)
                        .tint(layoverColor)
                    }
                    Text(layoverLabel)
                        .font(.teCaption)
                        .foregroundStyle(layoverColor)
                }

                Button(action: { withAnimation(.spring()) { showResults = true } }) {
                    Label("Find my options", systemImage: "fork.knife")
                        .font(.teHeadline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(Spacing.md)
                        .background(Color.teAccent)
                        .clipShape(RoundedRectangle(cornerRadius: Radius.md))
                }
            }
        }
        .padding(Spacing.base)
        .background(Color.teSurface)
        .clipShape(RoundedRectangle(cornerRadius: Radius.lg))
    }

    private var airportSelectorRow: some View {
        Button(action: { showAirportPicker = true }) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Airport").font(.teCaption).foregroundStyle(Color.teTertiary)
                    Text("\(selectedAirport?.city ?? "Select airport") (\(selectedAirport?.code ?? "—"))")
                        .font(.teBody)
                        .foregroundStyle(Color.tePrimary)
                }
                Spacer()
                Image(systemName: "chevron.down")
                    .font(.teCallout)
                    .foregroundStyle(Color.teAccent)
            }
            .padding(Spacing.sm)
            .background(Color.teBackground)
            .clipShape(RoundedRectangle(cornerRadius: Radius.sm))
        }
        .buttonStyle(.plain)
    }

    private var layoverResultsSection: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HStack {
                Text("You have time for:")
                    .font(.teTitle2)
                    .foregroundStyle(Color.tePrimary)
                Spacer()
                Text("\(layoverMinutes) min")
                    .font(.teHeadline)
                    .foregroundStyle(layoverColor)
            }

            if let airport = selectedAirport {
                Text(resultSummary(for: airport))
                    .font(.teCallout)
                    .foregroundStyle(Color.teSecondary)
            }

            layoverTip

            if reachableSpots.isEmpty {
                emptyResultsState
            } else {
                LazyVStack(spacing: Spacing.md) {
                    ForEach(reachableSpots, id: \.restaurant.id) { spot in
                        resultRow(spot)
                    }
                }
                if notFittingCount > 0 {
                    Text("\(notFittingCount) more spot\(notFittingCount == 1 ? "" : "s") at \(selectedAirport?.city ?? "this airport") don't fit a \(layoverMinutes) min layover.")
                        .font(.teCaption)
                        .foregroundStyle(Color.teTertiary)
                }
            }
        }
    }

    private func resultSummary(for airport: Airport) -> String {
        var bits: [String] = []
        let flight = flightNumber.trimmingCharacters(in: .whitespaces).uppercased()
        if !flight.isEmpty { bits.append(flight) }
        let gate = departingGate.trimmingCharacters(in: .whitespaces).uppercased()
        if !gate.isEmpty { bits.append("Gate \(gate)") }
        let context = bits.isEmpty ? "" : bits.joined(separator: " · ") + " · "
        if reachableSpots.isEmpty {
            return "\(context)\(airport.city) — nothing fits right now."
        }
        let quickest = reachableSpots.map(\.needed).min() ?? 0
        let noun = reachableSpots.count == 1 ? "spot" : "spots"
        return "\(context)\(reachableSpots.count) \(noun) fit — quickest needs \(quickest) min."
    }

    private var layoverTip: some View {
        Group {
            if layoverMinutes < 30 {
                LayoverTip(icon: "bolt.fill", color: .teAccentRed,
                           title: "Very tight",
                           message: "The list below is what's actually reachable — it may be empty. Grab something packaged at a kiosk and move.")
            } else if layoverMinutes < 60 {
                LayoverTip(icon: "bolt.fill", color: .teAccent,
                           title: "Quick bites only",
                           message: "Only short walks and fast meals fit. The list below is what's actually reachable.")
            } else if layoverMinutes < 90 {
                LayoverTip(icon: "checkmark.circle.fill", color: .teAccentGreen,
                           title: "Good window",
                           message: "Quick-bite and casual spots that fit the math. Skip full table service.")
            } else {
                LayoverTip(icon: "star.fill", color: .teAccentGreen,
                           title: "You have options",
                           message: "Full sit-down restaurants are on the table — the list below fits your window.")
            }
        }
    }

    private var emptyResultsState: some View {
        VStack(spacing: Spacing.md) {
            Image(systemName: "fork.knife.circle")
                .font(.system(size: 56))
                .foregroundStyle(Color.teTertiary)
            Text("Nothing fits this layover")
                .font(.teTitle2)
                .foregroundStyle(Color.tePrimary)
            Text("Try a longer layover, a different airport, or clear the gate — cross-terminal trips cost extra time where terminals aren't connected airside.")
                .font(.teBody)
                .foregroundStyle(Color.teSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, Spacing.xl)
    }

    private func resultRow(_ spot: ReachableSpot) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            RestaurantCard(restaurant: spot.restaurant)
                .onTapGesture { selectedRestaurant = spot.restaurant }
            HStack(spacing: Spacing.xs) {
                Label("≈\(spot.needed) min of \(layoverMinutes)", systemImage: "timer")
                Text("· \(spot.spare) min to spare")
                Spacer()
                if isAtGate(spot.restaurant) {
                    MiniTag(text: "At your gate", color: .teAccent)
                } else if isSameTerminal(spot.restaurant) {
                    MiniTag(text: "Same terminal", color: .teAccentGreen)
                } else if needsResecurity(for: spot.restaurant) {
                    MiniTag(text: "Re-security", color: .teAccentRed)
                }
            }
            .font(.teCaption)
            .foregroundStyle(Color.teSecondary)
        }
    }

    // MARK: - Helpers

    private var layoverColor: Color {
        if layoverMinutes < 30 { return .teAccentRed }
        if layoverMinutes < 60 { return .teAccent }
        return .teAccentGreen
    }

    private var layoverLabel: String {
        if layoverMinutes < 30 { return "Very tight — grab and go only" }
        if layoverMinutes < 60 { return "Quick bites only" }
        if layoverMinutes < 90 { return "Casual dining reachable" }
        return "Full sit-down options available"
    }
}

struct LayoverTip: View {
    let icon: String
    let color: Color
    let title: String
    let message: String

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.md) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundStyle(color)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.teHeadline)
                    .foregroundStyle(Color.tePrimary)
                Text(message)
                    .font(.teCallout)
                    .foregroundStyle(Color.teSecondary)
            }
        }
        .padding(Spacing.base)
        .background(color.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: Radius.lg))
        .overlay(RoundedRectangle(cornerRadius: Radius.lg).stroke(color.opacity(0.2)))
    }
}
