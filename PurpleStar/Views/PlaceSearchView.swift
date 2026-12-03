import SwiftUI
import MapKit
import CoreLocation

/// A selected birthplace and its UTC offset at the reference date.
struct BirthPlace: Hashable {
    let name: String
    let longitude: Double
    let utcOffsetMinutes: Int
    let timeZoneId: String?
}

@MainActor
private final class PlaceSearchCompleter: NSObject, ObservableObject, MKLocalSearchCompleterDelegate {
    enum State {
        case idle, searching, failed
        case results([MKLocalSearchCompletion])
    }

    @Published private(set) var state: State = .idle
    private(set) var query = ""
    private var pending: Task<Void, Never>?
    private var active: MKLocalSearchCompleter?

    func update(_ query: String) {
        pending?.cancel()
        pending = nil
        let previous = active
        active = nil
        previous?.cancel()
        self.query = query
        guard !query.isEmpty else {
            state = .idle
            return
        }

        state = .searching
        pending = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(250))
            guard !Task.isCancelled, let self else { return }
            // Each query owns its completer so late callbacks cannot replace newer results.
            let request = MKLocalSearchCompleter()
            request.delegate = self
            request.resultTypes = .address
            self.active = request
            request.queryFragment = query
        }
    }

    nonisolated func completerDidUpdateResults(_ completer: MKLocalSearchCompleter) {
        let requestID = ObjectIdentifier(completer)
        DispatchQueue.main.async {
            guard let active = self.active, ObjectIdentifier(active) == requestID else { return }
            self.state = .results(Array(active.results.prefix(8)))
        }
    }

    nonisolated func completer(_ completer: MKLocalSearchCompleter, didFailWithError error: Error) {
        let requestID = ObjectIdentifier(completer)
        DispatchQueue.main.async {
            guard let active = self.active, ObjectIdentifier(active) == requestID else { return }
            self.state = .failed
        }
    }
}

struct PlaceSearchView: View {
    /// Used to look up the birthplace's historical UTC offset, including daylight saving.
    var referenceDate: Date?
    let onSelect: (BirthPlace) -> Void

    @Environment(\.dismiss) private var dismiss
    @StateObject private var completer = PlaceSearchCompleter()
    @State private var query = ""
    @State private var selection: MKLocalSearchCompletion?
    @State private var resolutionError: LocalizedStringKey?

    private var fragment: String { query.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                            .foregroundStyle(Theme.textSecondary)
                            .accessibilityHidden(true)
                        TextField("Search city or address…", text: $query)
                            .frame(maxWidth: .infinity)
                            .contentShape(Rectangle())
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.words)
                        if !query.isEmpty {
                            Button {
                                query = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(Theme.textTertiary)
                            }
                            .buttonStyle(.borderless)
                            .accessibilityLabel("Clear search")
                        }
                    }
                    .disabled(selection != nil)
                }
                if let resolutionError {
                    Label(resolutionError, systemImage: "exclamationmark.circle")
                        .foregroundStyle(Theme.textSecondary)
                }
                searchResults
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollContentBackground(.hidden)
            .background(Theme.bgBottom.ignoresSafeArea())
            .navigationTitle("Birthplace")
            .navigationBarTitleDisplayMode(.inline)
            .onChange(of: fragment, initial: true) { _, newValue in
                resolutionError = nil
                completer.update(newValue)
            }
            .task(id: selection) {
                if let selection { await resolve(selection) }
            }
            .onDisappear {
                selection = nil
                completer.update("")
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        selection = nil
                        dismiss()
                    }
                    .tint(Theme.gold)
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    @ViewBuilder
    private var searchResults: some View {
        if fragment.isEmpty {
            Label("Enter a city and state, province, or country.", systemImage: "mappin.and.ellipse")
                .foregroundStyle(Theme.textSecondary)
        } else if completer.query != fragment {
            ProgressView("Searching…")
        } else {
            switch completer.state {
            case .idle, .searching:
                ProgressView("Searching…")
            case .failed:
                Label("Search unavailable. Check your connection and try again.", systemImage: "exclamationmark.circle")
                    .foregroundStyle(Theme.textSecondary)
                Button("Try Again") { completer.update(fragment) }
                    .tint(Theme.gold)
            case .results(let results):
                if results.isEmpty {
                    Label("No places found. Try adding a state, province, or country.", systemImage: "mappin.slash")
                        .foregroundStyle(Theme.textSecondary)
                } else {
                    ForEach(results, id: \.self) { result in
                        resultRow(result)
                    }
                }
            }
        }
    }

    private func resultRow(_ result: MKLocalSearchCompletion) -> some View {
        Button {
            guard selection == nil, completer.query == fragment else { return }
            resolutionError = nil
            selection = result
        } label: {
            HStack {
                Image(systemName: "mappin.circle.fill")
                    .foregroundStyle(Theme.gold)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(result.title)
                        .font(AppFont.body(15))
                        .foregroundStyle(Theme.textPrimary)
                    if !result.subtitle.isEmpty {
                        Text(result.subtitle)
                            .font(AppFont.caption(11))
                            .foregroundStyle(Theme.textSecondary)
                    }
                }
                Spacer()
                if selection === result {
                    ProgressView().accessibilityLabel("Resolving birthplace…")
                }
            }
            .contentShape(Rectangle())
        }
        .disabled(selection != nil)
    }

    private func resolve(_ completion: MKLocalSearchCompletion) async {
        let date = referenceDate ?? Date()
        let request = MKLocalSearch.Request(completion: completion)
        do {
            let response = try await MKLocalSearch(request: request).start()
            try Task.checkCancellation()
            guard selection === completion else { return }
            guard let item = response.mapItems.first,
                  let location = item.placemark.location,
                  CLLocationCoordinate2DIsValid(location.coordinate) else {
                fail("Couldn’t find this place. Try again or choose another result.", for: completion)
                return
            }

            var timeZone = item.placemark.timeZone
            if timeZone == nil {
                let geocoder = CLGeocoder()
                let placemarks = try? await geocoder.reverseGeocodeLocation(location)
                timeZone = placemarks?.first?.timeZone
            }
            try Task.checkCancellation()
            guard selection === completion else { return }
            guard let timeZone else {
                fail("Couldn’t confirm this place’s time zone. Try again or choose a nearby city.", for: completion)
                return
            }

            let placemark = item.placemark
            let city = placemark.locality ?? item.name ?? completion.title
            var parts: [String] = []
            for part in [city, placemark.administrativeArea, placemark.country].compactMap({ $0 }) {
                if !part.isEmpty, !parts.contains(where: { $0.caseInsensitiveCompare(part) == .orderedSame }) {
                    parts.append(part)
                }
            }
            let place = BirthPlace(
                name: parts.joined(separator: ", "),
                longitude: location.coordinate.longitude,
                utcOffsetMinutes: timeZone.secondsFromGMT(for: date) / 60,
                timeZoneId: timeZone.identifier
            )
            selection = nil
            onSelect(place)
            dismiss()
        } catch {
            fail("Couldn’t find this place. Try again or choose another result.", for: completion)
        }
    }

    private func fail(_ message: LocalizedStringKey, for completion: MKLocalSearchCompletion) {
        guard !Task.isCancelled, selection === completion else { return }
        resolutionError = message
        selection = nil
    }
}
