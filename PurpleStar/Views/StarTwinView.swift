import SwiftUI

/// Star Twin 名人同盘 —— 爆点页：和乔布斯/马斯克/周杰伦共享同一个命宫主星。
/// 含分享海报导出（ImageRenderer → ShareLink），是产品的病毒传播载体。
struct StarTwinView: View {
    let result: ChartResult

    @State private var revealed = false
    @State private var twin: TwinResult?
    @State private var errorMessage: String?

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
                        if let top = twin.matches?.first {
                            PosterButton(poster: SharePoster(edition: "Star Twin", headline: top.nameEn,
                                bodyText: top.descriptionEn, note: "\(top.score)%", branches: 8))
                        }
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
