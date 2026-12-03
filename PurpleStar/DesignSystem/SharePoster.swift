import SwiftUI
import UniformTypeIdentifiers

/// One typesetting system for all six export surfaces. No profile fields are accepted.
struct SharePoster: View {
    let edition: LocalizedStringKey
    let headline: String
    var bodyText = ""
    var note = ""
    var branches: Int = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center) {
                Text("Purple Star").font(.system(size: 18, weight: .semibold, design: .serif))
                    .foregroundStyle(Self.paper)
                Spacer()
                Text("紫微斗数").font(.system(size: 12)).foregroundStyle(Self.brass)
            }
            rule.padding(.top, 12)
            chart.frame(width: 108, height: 108).frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.top, 12).accessibilityHidden(true)
            Text(edition).font(.system(size: 12, weight: .semibold)).foregroundStyle(Self.brass)
                .padding(.bottom, 11)
            Text(headline)
                .font(.system(size: 31, weight: .medium, design: .serif))
                .foregroundStyle(Self.paper).lineLimit(5).minimumScaleFactor(0.68)
                .lineSpacing(2).layoutPriority(2)
            if !bodyText.isEmpty {
                Text(bodyText).font(.system(size: 14)).foregroundStyle(Self.secondary)
                    .lineSpacing(3).lineLimit(5).minimumScaleFactor(0.78)
                    .padding(.top, 13).layoutPriority(1)
            }
            Spacer(minLength: 9)
            rule.padding(.bottom, 10)
            if !note.isEmpty {
                Text(note).font(.system(size: 11, weight: .medium)).foregroundStyle(Self.brass)
                    .lineLimit(2).minimumScaleFactor(0.8).padding(.bottom, 5)
            }
            Text("For reflection and entertainment.").font(.system(size: 10))
                .foregroundStyle(Self.secondary)
        }
        .padding(28)
        .frame(width: 360, height: 480, alignment: .topLeading)
        .background(Self.ink)
        .environment(\.dynamicTypeSize, .large)
    }

    private var rule: some View {
        Rectangle().fill(Self.brass.opacity(0.4)).frame(height: 0.5)
    }

    private var chart: some View {
        Canvas { context, size in
            let c = CGPoint(x: size.width / 2, y: size.height / 2)
            func point(_ r: CGFloat, _ a: Double) -> CGPoint {
                CGPoint(x: c.x + r * CGFloat(cos(a)), y: c.y + r * CGFloat(sin(a)))
            }
            for r in [CGFloat(49), 42, 28, 12] {
                context.stroke(Path(ellipseIn: CGRect(x: c.x-r, y: c.y-r, width: 2*r, height: 2*r)),
                               with: .color(Self.brass.opacity(0.62)), lineWidth: 0.55)
            }
            for i in 0..<48 {
                let a = Double(i) * .pi / 24 - .pi / 2
                var tick = Path()
                tick.move(to: point(i.isMultiple(of: 4) ? 28 : 46, a))
                tick.addLine(to: point(49, a))
                context.stroke(tick, with: .color(Self.brass.opacity(0.55)), lineWidth: 0.55)
            }
            var orbit = Path()
            for (i, index) in [0, 2, 5, 7, 10].enumerated() {
                let a = Double(index + branches % 12) * .pi / 6 - .pi / 2
                let p = point(i.isMultiple(of: 2) ? 34 : 21, a)
                if i == 0 { orbit.move(to: p) } else { orbit.addLine(to: p) }
                context.fill(Path(ellipseIn: CGRect(x: p.x-1.5, y: p.y-1.5, width: 3, height: 3)), with: .color(Self.paper))
            }
            context.stroke(orbit, with: .color(Self.brass), lineWidth: 0.75)
        }
    }

    private static let ink = Color(hex: "171921")
    private static let paper = Color(hex: "F4EFE5")
    private static let secondary = Color(hex: "D0C9BD")
    private static let brass = Color(hex: "DBBF8C")
}

struct PosterButton: View {
    var title: LocalizedStringKey = "Share poster"
    let poster: SharePoster
    @Environment(\.locale) private var locale
    @State private var preview: PosterShareItem?
    @State private var failed = false

    var body: some View {
        Button {
            let renderer = ImageRenderer(content: poster.environment(\.locale, locale))
            renderer.scale = 3
            renderer.isOpaque = true
            if let data = renderer.uiImage?.pngData(), let image = UIImage(data: data) {
                preview = PosterShareItem(data: data, image: image)
            } else {
                failed = true
            }
        } label: {
            Label(title, systemImage: "square.and.arrow.up").frame(minHeight: 44)
        }
        .buttonStyle(.plain)
        .foregroundStyle(Theme.gold)
        .sheet(item: $preview) { item in
            NavigationStack {
                GeometryReader { geometry in
                    ScrollView {
                        Image(uiImage: item.image).resizable().scaledToFit()
                            .frame(maxWidth: max(1, min(420, geometry.size.width - 32,
                                                       (geometry.size.height - 32) * 0.75)))
                            .frame(maxWidth: .infinity).padding(.vertical, 16)
                            .accessibilityLabel("Share poster")
                    }
                    .background(Theme.bgBottom)
                }
                .navigationTitle("Poster preview").navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Done") { preview = nil }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        ShareLink(item: item, preview: SharePreview("Purple Star", image: Image(uiImage: item.image)))
                    }
                }
            }
        }
        .alert("Could not create the poster", isPresented: $failed) {
            Button("OK", role: .cancel) {}
        }
    }
}

struct PosterShareItem: Identifiable, Transferable {
    let id = UUID()
    let data: Data
    let image: UIImage

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .png) { $0.data }
            .suggestedFileName("Purple Star")
    }
}
