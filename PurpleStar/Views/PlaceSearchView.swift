import SwiftUI
import MapKit
import CoreLocation

/// 出生地（地图选点结果）：名称 + 经度 + 该出生日期的时区偏移
struct BirthPlace: Hashable {
    let name: String
    let longitude: Double
    let utcOffsetMinutes: Int
    let timeZoneId: String?
}

/// MapKit 地点搜索：输入城市/地址 → 选点 → 自动带出经纬度与出生日期当天的时区偏移。
/// 替代手动输入经纬度（原方案已废弃）。
final class PlaceSearchCompleter: NSObject, ObservableObject, MKLocalSearchCompleterDelegate {
    @Published var results: [MKLocalSearchCompletion] = []
    private let completer = MKLocalSearchCompleter()

    override init() {
        super.init()
        completer.delegate = self
        completer.resultTypes = [.address, .pointOfInterest]
    }

    func update(_ query: String) {
        completer.queryFragment = query
    }

    func completerDidUpdateResults(_ completer: MKLocalSearchCompleter) {
        DispatchQueue.main.async { self.results = completer.results }
    }

    func completer(_ completer: MKLocalSearchCompleter, didFailWithError error: Error) {
        DispatchQueue.main.async { self.results = [] }
    }
}

struct PlaceSearchView: View {
    /// 用于计算出生日期当天的时区偏移（含历史夏令时）
    var referenceDate: Date?
    let onSelect: (BirthPlace) -> Void

    @Environment(\.dismiss) private var dismiss
    @StateObject private var completer = PlaceSearchCompleter()
    @State private var query = ""
    @State private var resolving = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                            .foregroundStyle(Theme.textSecondary)
                        TextField("Search city or address…", text: $query)
                            .frame(maxWidth: .infinity)
                            .contentShape(Rectangle())
                            .autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                        if !query.isEmpty {
                            Button {
                                query = ""
                            } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundStyle(Theme.textTertiary)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                if completer.results.isEmpty {
                    Section {
                        Label("Type a city or address above 在上方输入城市或地址", systemImage: "mappin.and.ellipse")
                            .foregroundStyle(Theme.textSecondary)
                    }
                }
                ForEach(Array(completer.results.prefix(8).enumerated()), id: \.offset) { _, result in
                    Button {
                        resolve(result)
                    } label: {
                        HStack {
                            Image(systemName: "mappin.circle.fill")
                                .foregroundStyle(Theme.gold)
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
                            if resolving { ProgressView() }
                        }
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.bgBottom.ignoresSafeArea())
            .navigationTitle("Birthplace 出生地")
            .navigationBarTitleDisplayMode(.inline)
            .onChange(of: query) { _, newValue in
                completer.update(newValue)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }.tint(Theme.gold)
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private func resolve(_ completion: MKLocalSearchCompletion) {
        resolving = true
        let request = MKLocalSearch.Request(completion: completion)
        MKLocalSearch(request: request).start { response, _ in
            guard let item = response?.mapItems.first else {
                DispatchQueue.main.async { resolving = false }
                return
            }
            let coord = item.placemark.coordinate
            let name = item.placemark.locality ?? item.name ?? completion.title
            let loc = CLLocation(latitude: coord.latitude, longitude: coord.longitude)
            CLGeocoder().reverseGeocodeLocation(loc) { marks, _ in
                let tz = marks?.first?.timeZone ?? TimeZone.current
                let ref = referenceDate ?? Date()
                let offset = tz.secondsFromGMT(for: ref) / 60
                let place = BirthPlace(
                    name: name,
                    longitude: coord.longitude,
                    utcOffsetMinutes: offset,
                    timeZoneId: tz.identifier
                )
                DispatchQueue.main.async {
                    resolving = false
                    onSelect(place)
                    dismiss()
                }
            }
        }
    }
}
