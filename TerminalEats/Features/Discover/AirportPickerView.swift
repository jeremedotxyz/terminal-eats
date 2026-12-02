import SwiftUI

struct AirportPickerView: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var selectedAirport: Airport?
    @State private var searchText = ""

    var filtered: [Airport] {
        if searchText.isEmpty { return Airport.all }
        return Airport.all.filter {
            $0.code.localizedCaseInsensitiveContains(searchText) ||
            $0.city.localizedCaseInsensitiveContains(searchText) ||
            $0.name.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            List(filtered) { airport in
                Button(action: {
                    selectedAirport = airport
                    dismiss()
                }) {
                    HStack(spacing: Spacing.md) {
                        Text(airport.code)
                            .font(.teTitle2)
                            .foregroundStyle(Color.teAccent)
                            .frame(width: 48)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(airport.city)
                                .font(.teHeadline)
                                .foregroundStyle(Color.tePrimary)
                            Text(airport.name)
                                .font(.teCallout)
                                .foregroundStyle(Color.teSecondary)
                                .lineLimit(1)
                        }
                        Spacer()
                        if selectedAirport?.code == airport.code {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundStyle(Color.teAccent)
                        }
                    }
                }
                .buttonStyle(.plain)
                .listRowBackground(Color.teSurface)
            }
            .listStyle(.plain)
            .background(Color.teBackground)
            .navigationTitle("Choose Airport")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, prompt: "City, airport, or code")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(Color.teAccent)
                }
            }
        }
    }
}
