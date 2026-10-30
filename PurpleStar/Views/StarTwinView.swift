import SwiftUI

/// Star Twin 名人同盘 —— 爆点页：和乔布斯/马斯克/周杰伦共享同一个命宫主星。
/// 含分享海报导出（ImageRenderer → ShareLink），是产品的病毒传播载体。
struct StarTwinView: View {
    let result: ChartResult

    @State private var revealed = false
    @State private var twin: TwinResult?
    @State private var errorMessage: String?
    @State private var posterImage: UIImage?
    @State private var shareItem: PosterShareItem?

    private var birth: BirthInfo? { result.chart.birthInfo }

    var body: some View {
        ZStack {
            CosmicBackground()

            ScrollView {
                VStack(spacing: 16) {
                    if let twin {
                        identityCard(twin)
                        if let top = twin.matches?.first {
                            Text("Your cosmic twin is… 你的星盘双生子是——")
                                .font(AppFont.cjk(13))
                                .foregroundStyle(Theme.gold.opacity(0.8))
                                .frame(maxWidth: .infinity, alignment: .center)
                                .padding(.top, 4)
                            topMatchCard(top)
                                .opacity(revealed ? 1 : 0)
                                .scaleEffect(revealed ? 1 : 0.92)
                                .animation(.spring(response: 0.55, dampingFraction: 0.75), value: revealed)
                        }
                        if let rest = twin.matches?.dropFirst(), !rest.isEmpty {
                            otherMatches(Array(rest))
                        }
                        shareSection
                    } else if let errorMessage {
                        errorCard(errorMessage)
                    } else {
                        ProgressView("Consulting the stars…")
                            .tint(Theme.gold)
                            .padding(.top, 80)
                    }
                    Spacer(minLength: 30)
                }
                .padding(16)
            }
        }
        .navigationTitle("Star Twin")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            load()
            try? await Task.sleep(nanoseconds: 900_000_000)
            withAnimation { revealed = true }
        }
    }

    // MARK: - 加载

    private func load() {
        guard let birth else {
            errorMessage = "Birth info missing — cast a chart first."
            return
        }
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                let t = try ZiweiEngine.shared.matchFamousTwin(birth: birth)
                DispatchQueue.main.async {
                    self.twin = t
                    self.renderPoster(t)
                }
            } catch {
                DispatchQueue.main.async { self.errorMessage = error.localizedDescription }
            }
        }
    }

    // MARK: - 身份卡（「你的命宫主星」= 可晒身份标签）

    private func identityCard(_ twin: TwinResult) -> some View {
        GlassCard(padding: 16) {
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(english: "Your Cosmic Identity", chinese: "命宫主星")
                HStack(spacing: 8) {
                    ForEach(twin.user?.mingGongMajorStars ?? [], id: \.self) { star in
                        ChipBadge(text: "\(star) · \(Glossary.starEN[star] ?? "")", highlighted: true)
                    }
                }
                if let ju = twin.user?.wuxingJuName {
                    Text("\(ju) · \(Glossary.juEN[ju] ?? "")")
                        .font(AppFont.caption(11))
                        .foregroundColor(Theme.textSecondary)
                }
                Text("One of 14 emperor stars rules your Life Palace — rarer than any zodiac sign.")
                    .font(AppFont.caption(11))
                    .foregroundColor(Theme.textSecondary)
            }
        }
    }

    // // MARK: - 头名同盘卡

    private func topMatchCard(_ match: TwinMatch) -> some View {
        GlassCard(padding: 18) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("YOUR STAR TWIN")
                            .font(AppFont.caption(10, weight: .bold))
                            .foregroundColor(Theme.gold)
                            .tracking(2)
                        Text(match.nameEn)
                            .font(AppFont.display(28))
                            .foregroundColor(Theme.textPrimary)
                        Text("\(match.name) · \(match.descriptionEn)")
                            .font(AppFont.cjk(12))
                            .foregroundColor(Theme.textSecondary)
                    }
                    Spacer()
                    scoreRing(match.score)
                }

                GoldHairline()

                VStack(alignment: .leading, spacing: 6) {
                    ForEach(match.matchedOn, id: \.self) { line in
                        HStack(spacing: 6) {
                            Text("✦").font(.system(size: 8)).foregroundColor(Theme.gold)
                            Text(line)
                                .font(AppFont.caption(11))
                                .foregroundColor(Theme.accentText)
                        }
                    }
                }

                Text(match.notableEn)
                    .font(AppFont.body(12))
                    .foregroundColor(Theme.textSecondary)
                    .italic()
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func scoreRing(_ score: Int) -> some View {
        ZStack {
            Circle()
                .stroke(Theme.gold.opacity(0.2), lineWidth: 5)
            Circle()
                .trim(from: 0, to: CGFloat(score) / 100)
                .stroke(Theme.goldGradient, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .rotationEffect(.degrees(-90))
            VStack(spacing: 0) {
                Text("\(score)")
                    .font(AppFont.mono(18, weight: .bold))
                    .foregroundColor(Theme.goldBright)
                Text("MATCH")
                    .font(AppFont.caption(7, weight: .bold))
                    .foregroundColor(Theme.textTertiary)
            }
        }
        .frame(width: 64, height: 64)
    }

    // MARK: - 其余同盘

    private func otherMatches(_ matches: [TwinMatch]) -> some View {
        GlassCard(padding: 16) {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader(english: "Also In Your Orbit", chinese: "同盘群星")
                ForEach(matches, id: \.id) { match in
                    HStack(alignment: .top, spacing: 10) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(match.nameEn) · \(match.name)")
                                .font(AppFont.body(13, weight: .semibold))
                                .foregroundColor(Theme.textPrimary)
                            Text(match.descriptionEn)
                                .font(AppFont.caption(10))
                                .foregroundColor(Theme.textSecondary)
                                .lineLimit(1)
                        }
                        Spacer()
                        Text("\(match.score)")
                            .font(AppFont.mono(13, weight: .bold))
                            .foregroundColor(Theme.gold)
                    }
                    if match.id != matches.last?.id {
                        GoldHairline().opacity(0.4)
                    }
                }
            }
        }
    }

    // MARK: - 分享（病毒外传）

    private var shareSection: some View {
        VStack(spacing: 10) {
            if let shareItem {
                ShareLink(
                    item: shareItem,
                    preview: SharePreview(
                        "My Star Twin — Purple Star Astrology",
                        image: Image(uiImage: posterImage ?? UIImage())
                    )
                ) {
                    PrimaryGoldButton(title: "Share My Star Twin", chinese: "晒出你的同盘") {}
                }
            } else {
                ProgressView().tint(Theme.gold)
            }

            Text("Every poster carries the Purple Star wordmark — your share is our growth loop.")
                .font(AppFont.caption(9))
                .foregroundColor(Theme.textTertiary)
        }
    }

    private func renderPoster(_ twin: TwinResult) {
        guard let top = twin.matches?.first else { return }
        let poster = TwinPosterView(twin: twin, topMatch: top)
        let renderer = ImageRenderer(content: poster.frame(width: 360, height: 480))
        renderer.scale = 3
        if let ui = renderer.uiImage, let data = ui.pngData() {
            self.posterImage = ui
            self.shareItem = PosterShareItem(data: data)
        }
    }

    private func errorCard(_ message: String) -> some View {
        GlassCard(padding: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Something went wrong")
                    .font(AppFont.title(15))
                    .foregroundColor(Theme.vermilion)
                Text(message)
                    .font(AppFont.body(12))
                    .foregroundColor(Theme.textSecondary)
            }
        }
    }
}

// MARK: - 分享海报（ImageRenderer 渲染源）

struct TwinPosterView: View {
    let twin: TwinResult
    let topMatch: TwinMatch

    var body: some View {
        ZStack {
            Theme.heroGradient

            VStack(spacing: 14) {
                LuopanView(size: 150, highlightBranch: twin.user?.mingGongBranch, animated: false)
                    .padding(.top, 22)

                Text("MY STAR TWIN")
                    .font(AppFont.caption(11, weight: .bold))
                    .foregroundColor(Theme.gold)
                    .tracking(4)

                Text(topMatch.nameEn)
                    .font(AppFont.display(34))
                    .foregroundColor(Theme.textPrimary)
                    .multilineTextAlignment(.center)

                Text(topMatch.descriptionEn)
                    .font(AppFont.body(12))
                    .foregroundColor(Theme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 28)

                HStack(spacing: 6) {
                    ForEach(twin.user?.mingGongMajorStars ?? [], id: \.self) { star in
                        Text("\(star) · \(Glossary.starEN[star] ?? "")")
                            .font(AppFont.caption(10, weight: .semibold))
                            .padding(.horizontal, 8).padding(.vertical, 4)
                            .background(Theme.gold.opacity(0.2))
                            .foregroundColor(Theme.goldBright)
                            .clipShape(Capsule())
                    }
                }

                Text("\(topMatch.score)% chart match · Life Palace resonance")
                    .font(AppFont.mono(11))
                    .foregroundColor(Theme.gold)

                Spacer()

                VStack(spacing: 3) {
                    Text("✦ Purple Star Astrology ✦")
                        .font(AppFont.title(13))
                        .foregroundColor(Theme.gold)
                    Text("紫微斗数 · The astrology Chinese emperors kept for themselves")
                        .font(AppFont.caption(8))
                        .foregroundColor(Theme.textTertiary)
                }
                .padding(.bottom, 18)
            }
            .padding(.horizontal, 16)
        }
    }
}

// MARK: - 分享载体（PNG 文件导出）

struct PosterShareItem: Transferable {
    let data: Data

    static var transferRepresentation: some TransferRepresentation {
        FileRepresentation(exportedContentType: .png) { item in
            let url = FileManager.default.temporaryDirectory
                .appendingPathComponent("purplestar-star-twin.png")
            try item.data.write(to: url)
            return SentTransferredFile(url)
        }
    }
}

// MARK: - PrimaryGoldButton 复用（HomeComponents 定义于 Views/HomeComponents.swift）
// 若 HomeComponents 尚未提供带空 action 的便捷形式，下面的调用点使用其既有初始化。
