import SwiftUI

struct MyFlightView: View {
    @State private var flightNumber = ""
    @State private var departingGate = ""
    @State private var layoverMinutes = 90
    @State private var showResults = false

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
        }
    }

    // MARK: - Sections

    private var flightInputCard: some View {
        VStack(alignment: .leading, spacing: Spacing.base) {
            Text("Your layover")
                .font(.teTitle2)
                .foregroundStyle(Color.tePrimary)

            VStack(spacing: Spacing.md) {
                HStack(spacing: Spacing.md) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Flight").font(.teCaption).foregroundStyle(Color.teTertiary)
                        TextField("e.g. AA1234", text: $flightNumber)
                            .font(.teBody)
                            .textFieldStyle(.plain)
                            .padding(Spacing.sm)
                            .background(Color.teBackground)
                            .clipShape(RoundedRectangle(cornerRadius: Radius.sm))
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Gate").font(.teCaption).foregroundStyle(Color.teTertiary)
                        TextField("e.g. B22", text: $departingGate)
                            .font(.teBody)
                            .textFieldStyle(.plain)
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

            if layoverMinutes < 30 {
                LayoverTip(icon: "bolt.fill", color: .teAccentRed,
                           title: "Very tight",
                           message: "Skip the food. Grab something packaged at a kiosk and move.")
            } else if layoverMinutes < 60 {
                LayoverTip(icon: "bolt.fill", color: .teAccent,
                           title: "Quick bites only",
                           message: "Quick-bite spots within 5 min of your gate. No sit-down.")
            } else if layoverMinutes < 90 {
                LayoverTip(icon: "checkmark.circle.fill", color: .teAccentGreen,
                           title: "Good window",
                           message: "Quick-bite and casual spots. Skip full table service.")
            } else {
                LayoverTip(icon: "star.fill", color: .teAccentGreen,
                           title: "You have options",
                           message: "Full sit-down restaurants are on the table. Enjoy yourself.")
            }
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
