import SwiftUI

/// 首页 —— 打开即「今日你」：一句锋利的断言，不是功能菜单。
/// 断言长按可晒（社交货币）；菜单沉底；深度可发现。
struct HomeView: View {
    @State private var showInput = false
    @State private var showFriends = false
    @State private var showOracle = false
    @State private var showJournal = false
    @State private var showLuckyHours = false
    @State private var engineVersion = "local"
    @State private var lifeStar: String?
    @AppStorage("purplestar_share_hint_count") private var shareHintCount = 0

    @ObservedObject private var chartStore = ChartStore.shared
    @ObservedObject private var store = FriendsStore.shared

    private var assertion: String {
        DailyAssertion.today(birth: store.myInput)
    }

    var body: some View {
        NavigationStack {
            List {
                todaySection
                if chartStore.mine.isEmpty {
                    startHereSection
                }
                actionsSection
                aboutSection
            }
            .scrollContentBackground(.hidden)
            .background(Theme.bgBottom)
            .navigationDestination(isPresented: $showInput) {
                BirthInputView()
            }
            .navigationDestination(isPresented: $showFriends) {
                FriendsView()
            }
            .navigationDestination(isPresented: $showOracle) {
                AskOracleView()
            }
            .navigationDestination(isPresented: $showJournal) {
                PredictionJournalView()
            }
            .navigationDestination(isPresented: $showLuckyHours) {
                LuckyHourPickerView()
            }
        }
        .tint(Theme.gold)
        .preferredColorScheme(.dark)
        .task {
            if shareHintCount < 3 { shareHintCount += 1 }
            Task.detached(priority: .utility) {
                let v = ZiweiEngine.shared.engineVersion
                let star = Self.fetchLifeStar(input: FriendsStore.shared.myInput)
                await MainActor.run {
                    engineVersion = (v.isEmpty || v == "…" || v == "unknown") ? "local" : v
                    lifeStar = star
                }
            }
        }
    }

    // MARK: - 今日你（情绪主视觉）

    private var todaySection: some View {
        Section {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(Self.dateText())
                            .font(AppFont.body(12, weight: .medium))
                            .foregroundStyle(Theme.textSecondary)
                        if let lifeStar {
                            Text("for the \(lifeStar) in your 命宫")
                                .font(AppFont.cjk(10))
                                .foregroundStyle(Theme.gold.opacity(0.7))
                        }
                    }
                    Spacer()
                    Text(MoonPhase.today().symbol)
                        .font(AppFont.title(20))
                }

                Text(assertion)
                    .font(AppFont.display(23))
                    .foregroundStyle(Theme.textPrimary)
                    .lineSpacing(5)
                    .fixedSize(horizontal: false, vertical: true)
                    .animation(.easeInOut(duration: 0.35), value: assertion)

                GoldHairline()
                    .frame(width: 48)

                HStack {
                    if shareHintCount < 3 {
                        Text("长按这句话可分享 · long-press to share")
                            .font(AppFont.caption(9))
                            .foregroundStyle(Theme.textTertiary)
                            .transition(.opacity)
                    }
                    Spacer()
                    Button {
                        showInput = true
                    } label: {
                        Text("See why 排盘看根因 →")
                            .font(AppFont.body(12, weight: .medium))
                            .foregroundStyle(Theme.gold)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 8)
            .contextMenu {
                let data = Self.renderAssertionPoster(assertion, lifeStar: lifeStar)
                ShareLink(
                    item: PosterShareItem(data: data),
                    preview: SharePreview("Today's truth 今日断言",
                                          image: Image(uiImage: UIImage(data: data) ?? UIImage()))
                ) {
                    Label("Share this 晒这一句", systemImage: "square.and.arrow.up")
                }
            }
        }
    }

    // MARK: - 新手清单

    private var startHereSection: some View {
        Section {
            if chartStore.mine.isEmpty {
                startRow(n: 1, title: "Cast your first chart", zh: "排你的第一张命盘") {
                    showInput = true
                }
                startRow(n: 2, title: "Read your identity & life areas", zh: "读你的核心身份与领域") {
                    showInput = true
                }
                startRow(n: 3, title: "Add a friend and compare", zh: "加好友，看你们的合盘") {
                    showFriends = true
                }
            }
        } header: {
            Text("Start Here 从这里开始")
                .font(AppFont.cjk(12, weight: .semibold))
                .foregroundStyle(Theme.gold.opacity(0.85))
        }
    }

    private func startRow(n: Int, title: String, zh: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                ZStack {
                    Circle().stroke(Theme.gold.opacity(0.5), lineWidth: 1)
                        .frame(width: 28, height: 28)
                    Text("\(n)")
                        .font(AppFont.body(13, weight: .semibold))
                        .foregroundStyle(Theme.goldBright)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(AppFont.body(15, weight: .medium))
                        .foregroundStyle(Theme.textPrimary)
                    Text(zh)
                        .font(AppFont.cjk(10))
                        .foregroundStyle(Theme.textSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(AppFont.caption(10))
                    .foregroundStyle(Theme.textTertiary)
            }
        }
    }

    // MARK: - 工具菜单（沉底）

    private var actionsSection: some View {
        Section {
            actionRow(icon: "sparkles",
                      title: "Cast My Chart",
                      subtitle: "True solar time · 108-star system") {
                showInput = true
            }
            actionRow(icon: "person.2",
                      title: "Friends & Synastry",
                      subtitle: "Synastry · friend charts · invites") {
                showFriends = true
            }
            actionRow(icon: "moon.stars",
                      title: "Ask the Oracle",
                      subtitle: "Oracle — shake to draw") {
                showOracle = true
            }
            actionRow(icon: "clock.badge.checkmark",
                      title: "Lucky Hours",
                      subtitle: "Auspicious hours — when to act") {
                showLuckyHours = true
            }
            actionRow(icon: "checkmark.seal",
                      title: "Prediction Journal",
                      subtitle: "Intentions, judged by time") {
                showJournal = true
            }
        }
    }

    private func actionRow(icon: String, title: String, subtitle: String,
                           action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(AppFont.body(16))
                    .foregroundStyle(Theme.gold)
                    .frame(width: 26)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(AppFont.body(15, weight: .medium))
                        .foregroundStyle(Theme.textPrimary)
                    Text(subtitle)
                        .font(AppFont.cjk(10))
                        .foregroundStyle(Theme.textSecondary)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(AppFont.caption(10))
                    .foregroundStyle(Theme.textTertiary)
            }
        }
    }

    // MARK: - 页脚

    private var aboutSection: some View {
        Section {
            VStack(alignment: .leading, spacing: 6) {
                Text("Purple Star Astrology")
                    .font(AppFont.title(16))
                    .foregroundStyle(Theme.goldBright)
                Text("紫微斗数 · 真太阳时 · 全部在你的设备上计算")
                    .font(AppFont.cjk(11))
                    .foregroundStyle(Theme.textSecondary)
                Text("Chart engine \(engineVersion) · On-device · Private")
                    .font(AppFont.caption(10))
                    .foregroundStyle(Theme.textTertiary)
            }
            .frame(maxWidth: .infinity, alignment: .center)
            .listRowBackground(Color.clear)
        }
    }

    // MARK: - 辅助

    private static func dateText() -> String {
        let f = DateFormatter()
        f.dateFormat = "EEEE · MMM d"
        return f.string(from: Date()).uppercased()
    }

    private static func fetchLifeStar(input: BirthInput?) -> String? {
        guard let input else { return nil }
        guard let result = try? ZiweiEngine.shared.generate(input) else { return nil }
        guard let ming = result.chart.palaces.first(where: { $0.name == "命宫" }) else { return nil }
        return Glossary.starEN[ming.stars.first(where: { $0.type == "major" })?.name ?? ""] ?? "Life Palace star"
    }

    private static func renderAssertionPoster(_ text: String, lifeStar: String?) -> Data {
        let poster = ZStack {
            Theme.heroGradient
            VStack(spacing: 18) {
                Text(Self.dateText())
                    .font(AppFont.body(12))
                    .foregroundStyle(Theme.gold.opacity(0.75))
                Text(text)
                    .font(AppFont.display(26))
                    .foregroundStyle(Color(hex: "F2D9A0"))
                    .multilineTextAlignment(.center)
                    .lineSpacing(6)
                GoldHairline().frame(width: 56)
                if let lifeStar {
                    Text("for the \(lifeStar) in your 命宫")
                        .font(AppFont.cjk(12))
                        .foregroundStyle(Theme.gold.opacity(0.8))
                }
                Text("✦ Purple Star Astrology · 紫微斗数 ✦")
                    .font(AppFont.cjk(11))
                    .foregroundStyle(Theme.textTertiary)
            }
            .padding(36)
        }
        .frame(width: 390, height: 520)
        let renderer = ImageRenderer(content: poster)
        renderer.scale = 3
        return renderer.uiImage?.pngData() ?? Data()
    }
}

#Preview {
    HomeView()
}
