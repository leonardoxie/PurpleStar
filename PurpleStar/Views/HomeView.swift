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
            .listStyle(.insetGrouped)
            .navigationTitle("Purple Star")
            .navigationBarTitleDisplayMode(.inline)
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
            let input = store.myInput
            Task.detached(priority: .utility) {
                let v = ZiweiEngine.shared.engineVersion
                let star = Self.fetchLifeStar(input: input)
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
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text(Self.dateText()).font(.subheadline).foregroundStyle(Theme.textSecondary)
                    Spacer()
                    Image(systemName: "moon.stars").foregroundStyle(Theme.gold).accessibilityHidden(true)
                }
                Text(assertion)
                    .font(.system(.title2, design: .serif, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
                if let lifeStar {
                    Text(lifeStar).font(.subheadline).foregroundStyle(Theme.gold)
                }
                PosterButton(poster: SharePoster(edition: "Daily note", headline: assertion, note: Self.dateText()))
                    .font(.subheadline.weight(.medium))
            }
            .padding(.vertical, 10)
            .listRowBackground(Theme.cardSolid)
        } header: {
            Text("Daily note")
        }
    }

    private var startHereSection: some View {
        Section {
            actionRow(icon: "sparkles", title: "Create my birth chart",
                      subtitle: "You can continue without a birth time.") {
                showInput = true
            }
        } header: {
            Text("Start Here 从这里开始")
        }
    }

    // MARK: - 工具菜单（沉底）

    private var actionsSection: some View {
        Section {
            if !chartStore.mine.isEmpty {
                actionRow(icon: "sparkles",
                          title: "Create my birth chart",
                          subtitle: "True solar time · 108-star system") {
                    showInput = true
                }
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

    private func actionRow(icon: String, title: LocalizedStringKey, subtitle: LocalizedStringKey,
                           action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(AppFont.body(16))
                    .foregroundStyle(Theme.gold)
                    .frame(width: 26)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.body.weight(.medium))
                        .foregroundStyle(Theme.textPrimary)
                    Text(subtitle)
                        .font(.subheadline)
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
                Text("Purple Star: Zi Wei Dou Shu")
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
        let language = LocaleManager.shared.language
        if language != .system { f.locale = Locale(identifier: language.rawValue) }
        f.setLocalizedDateFormatFromTemplate("EEEEdMMM")
        return f.string(from: Date())
    }

    nonisolated private static func fetchLifeStar(input: BirthInput?) -> String? {
        guard let input else { return nil }
        guard let result = try? ZiweiEngine.shared.generate(input) else { return nil }
        guard let ming = result.chart.palaces.first(where: { $0.name == "命宫" }) else { return nil }
        return Glossary.starEN[ming.stars.first(where: { $0.type == "major" })?.name ?? ""] ?? "Life Palace star"
    }

}

#Preview {
    HomeView()
}
