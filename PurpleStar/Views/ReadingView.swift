import SwiftUI

/// 个人全盘解读 —— 竞品标配的 Personality Reading：
/// 身份（命宫主星）→ 优势/阴影 → 人生领域（命/夫妻/官禄）→ 当前大限 → 反思收束。
struct ReadingView: View {
    let birth: BirthInput?
    private let providedChart: ChartResult?

    init(birth: BirthInput) {
        self.birth = birth
        self.providedChart = nil
    }

    init(chartResult: ChartResult) {
        self.birth = nil
        self.providedChart = chartResult
    }

    @State private var chart: ChartResult?
    @State private var errorMessage: String?

    var body: some View {
        ZStack {
            CosmicBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if let chart {
                        identitySection(chart)
                        weeklySection(chart)
                        guidanceSection(chart)
                        strengthsShadowsSection
                        lifeAreasSection(chart)
                        allPalacesSection(chart)
                        timingSection(chart)
                        closingSection
                    } else if let errorMessage {
                        Text(errorMessage)
                            .font(AppFont.body(13))
                            .foregroundStyle(Theme.textSecondary)
                            .padding(20)
                    } else {
                        ProgressView("Writing your reading…")
                            .tint(Theme.gold)
                            .padding(.top, 80)
                    }
                    Spacer(minLength: 30)
                }
                .padding(18)
            }
        }
        .navigationTitle("My Reading 解读")
        .navigationBarTitleDisplayMode(.inline)
        .task { load() }
    }

    // MARK: - 加载

    private func load() {
        guard chart == nil else { return }
        if let provided = providedChart {
            chart = provided
            return
        }
        guard let birth else {
            errorMessage = "Birth info missing."
            return
        }
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                let r = try ZiweiEngine.shared.generate(birth)
                DispatchQueue.main.async { self.chart = r }
            } catch {
                DispatchQueue.main.async { self.errorMessage = error.localizedDescription }
            }
        }
    }

    private var lifePalaceStars: [StarProfile] {
        guard let chart else { return [] }
        let ming = chart.chart.palaces.first { $0.branch == chart.chart.mingGongBranch }
        let names = (ming?.stars ?? []).filter { $0.type == "major" }.map { $0.name }
        return names.compactMap { StarEncyclopedia.profile($0) }
    }

    // MARK: - 本周详批（streak 7 天解锁 · 成就带）

    @ViewBuilder
    private func weeklySection(_ chart: ChartResult) -> some View {
        if StreakStore.shared.currentStreak >= 7 {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 8) {
                    Image(systemName: "lock.open")
                        .foregroundStyle(Theme.jade)
                    Text("Weekly Reading 本周详批")
                        .font(AppFont.title(16))
                        .foregroundStyle(Theme.gold)
                }
                Text("Seven days of showing up. Here's the week — read it Monday, argue with it Friday.")
                    .font(AppFont.body(14))
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                if let birth {
                    let f = DailyFortuneEngine.fortune(birth: birth, date: Date())
                    VStack(alignment: .leading, spacing: 8) {
                        Text(f.theme)
                            .font(AppFont.display(18))
                            .foregroundStyle(Theme.goldBright)
                        Text(f.guidance)
                            .font(AppFont.body(13))
                            .foregroundStyle(Theme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                        Text(f.reflectionQuestion)
                            .font(AppFont.body(12))
                            .foregroundStyle(Theme.gold.opacity(0.85))
                            .italic()
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(Theme.cardSolid.opacity(0.85))
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
    }

    // MARK: - 身份

    private func identitySection(_ chart: ChartResult) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Your Core Identity")
                .font(AppFont.display(24))
                .foregroundStyle(Theme.goldBright)
            Text("命宫主星 · The stars on your throne")
                .font(AppFont.cjk(11))
                .foregroundStyle(Theme.gold.opacity(0.8))

            if lifePalaceStars.isEmpty {
                Text("Your Life Palace borrows its voice from the opposite palace — an open sky, read through others.")
                    .font(AppFont.body(14))
                    .foregroundStyle(Theme.textSecondary)
            } else {
                ForEach(lifePalaceStars, id: \.name) { profile in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(profile.nameEn)
                            .font(AppFont.title(17))
                            .foregroundStyle(Theme.textPrimary)
                        Text(profile.essence)
                            .font(AppFont.body(13))
                            .foregroundStyle(Theme.gold.opacity(0.9))
                            .italic()
                        Text(profile.personality)
                            .font(AppFont.body(14))
                            .foregroundStyle(Theme.textSecondary)
                            .lineSpacing(4)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.cardSolid.opacity(0.8))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }

            let ju = chart.chart.wuxingJuName
            Text("Your Five-Element bureau: \(ju) · \(Glossary.juEN[ju] ?? "") — the element that sets the tempo of your chart.")
                .font(AppFont.caption(11))
                .foregroundStyle(Theme.textTertiary)
        }
    }

    // MARK: - 行动指引（算命之后给出可执行建议）

    private static let practices = [
        "Pick the one task you've postponed twice this week. Do its smallest first step today — not the whole thing.",
        "Write down three things that went right this week and why. Your chart favors patterns over luck.",
        "Say no to one request that isn't yours to carry. Boundaries are this week's leverage.",
        "Reach out to the person you've been thinking about but haven't messaged. One honest sentence is enough.",
        "Protect your first hour of the day for your own work. The world can wait one hour.",
        "Finish something small and unfinished today. Completion restores momentum faster than ambition.",
        "Move your body for twenty minutes before any big decision this week. Strategy follows stamina.",
        "Review your spending in one category only. Clarity in one corner spreads to the rest.",
        "Ask for feedback from someone who will tell you the truth — then just listen.",
        "Spend thirty minutes on the skill you keep saying you'll start. Thirty minutes is a beginning.",
        "Clean one physical space you see every day. Outer order steadies the inner one.",
        "Before bed, name one thing you handled well today. Training attention is training fortune.",
    ]

    private func guidanceSection(_ chart: ChartResult) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Your Guidance 行动指引")
                .font(AppFont.title(18))
                .foregroundStyle(Theme.gold)
            Text("From insight to action — read the map, then walk it. 从洞察到行动。")
                .font(AppFont.caption(11))
                .foregroundStyle(Theme.textSecondary)

            guidanceRow(1, "Practice this week 本周练习", practiceFor(chart))
            if let star = lifePalaceStars.first {
                guidanceRow(2, "Growth path 成长路径", star.growth)
            }
            if let question = PalaceReadings.reading("命宫")?.question {
                guidanceRow(3, "Reflect tonight 今晚反思", question)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.cardSolid.opacity(0.85))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func guidanceRow(_ n: Int, _ title: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text("\(n)")
                .font(AppFont.display(15))
                .foregroundStyle(Theme.goldBright)
                .frame(width: 20)
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(AppFont.body(12, weight: .semibold))
                    .foregroundStyle(Theme.gold.opacity(0.9))
                Text(text)
                    .font(AppFont.body(13))
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// 确定性周练习：生辰 + ISO 周数 → 同一周同一练习
    private func practiceFor(_ chart: ChartResult) -> String {
        let week = Calendar.current.component(.weekOfYear, from: Date())
        let year = Calendar.current.component(.year, from: Date())
        let b = chart.chart.birthInfo
        var seed = b?.year ?? 1990
        seed += (b?.month ?? 1) * 37
        seed += (b?.day ?? 1) * 101
        seed += week * 13
        seed += year
        return Self.practices[abs(seed) % Self.practices.count]
    }

    // MARK: - 优势/阴影

    private var strengthsShadowsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Strengths & Shadows 优势与阴影")
                .font(AppFont.title(18))
                .foregroundStyle(Theme.gold)

            let strengths = Array(lifePalaceStars.flatMap { $0.strengths }.prefix(5))
            let shadows = Array(lifePalaceStars.flatMap { $0.shadows }.prefix(4))

            if !strengths.isEmpty {
                ForEach(strengths, id: \.self) { s in
                    labeledLine("＋", s, Theme.jade)
                }
            }
            if !shadows.isEmpty {
                ForEach(shadows, id: \.self) { s in
                    labeledLine("－", s, Theme.vermilion)
                }
            }
            if strengths.isEmpty && shadows.isEmpty {
                Text("Read through your borrowed stars — the opposite palace speaks in your chart.")
                    .font(AppFont.body(13))
                    .foregroundStyle(Theme.textSecondary)
            }
        }
    }

    // MARK: - 人生领域

    private func lifeAreasSection(_ chart: ChartResult) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Life Areas 人生领域")
                .font(AppFont.title(18))
                .foregroundStyle(Theme.gold)

            ForEach(["命宫", "夫妻", "官禄", "财帛", "福德", "迁移"], id: \.self) { palaceName in
                if let reading = PalaceReadings.reading(palaceName),
                   let palace = chart.chart.palaces.first(where: { $0.name == palaceName }) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(reading.nameEn)
                            .font(AppFont.title(15))
                            .foregroundStyle(Theme.textPrimary)
                        Text(reading.domain)
                            .font(AppFont.body(13))
                            .foregroundStyle(Theme.textSecondary)
                            .lineSpacing(3)
                            .fixedSize(horizontal: false, vertical: true)
                        let majors = palace.stars.filter { $0.type == "major" }.map { $0.name }
                        if !majors.isEmpty {
                            Text("Your stars here: " + majors.map { Glossary.star($0) }.joined(separator: " · "))
                                .font(AppFont.caption(11))
                                .foregroundStyle(Theme.gold.opacity(0.9))
                        }
                        Text(reading.question)
                            .font(AppFont.body(12))
                            .foregroundStyle(Theme.gold.opacity(0.8))
                            .italic()
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Theme.cardSolid.opacity(0.8))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
        }
    }

    // MARK: - 十二宫导航

    private func allPalacesSection(_ chart: ChartResult) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Explore All Palaces 十二宫")
                .font(AppFont.title(18))
                .foregroundStyle(Theme.gold)
            ForEach(chart.chart.palaces, id: \.branch) { palace in
                NavigationLink {
                    PalaceDetailView(palace: palace, chart: chart.chart)
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(Glossary.palace(palace.name))
                                .font(AppFont.body(14, weight: .medium))
                                .foregroundStyle(Theme.textPrimary)
                            let majors = palace.stars.filter { $0.type == "major" }.map { $0.name }
                            Text(majors.isEmpty ? "Empty · borrows" : majors.map { Glossary.star($0) }.joined(separator: " · "))
                                .font(AppFont.caption(10))
                                .foregroundStyle(Theme.gold.opacity(0.8))
                                .lineLimit(1)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(AppFont.caption(10))
                            .foregroundStyle(Theme.textTertiary)
                    }
                    .padding(.vertical, 6)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.cardSolid.opacity(0.8))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    // MARK: - 当前大限

    private func timingSection(_ chart: ChartResult) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Your Current Decade 当前大限")
                .font(AppFont.title(18))
                .foregroundStyle(Theme.gold)
            if chart.chart.daXians.indices.contains(chart.chart.currentDaXianIndex) {
                let dx = chart.chart.daXians[chart.chart.currentDaXianIndex]
                Text("Ages \(dx.startAge)–\(dx.endAge) unfold in the \(Glossary.palace(dx.palaceName)).")
                    .font(AppFont.body(14))
                    .foregroundStyle(Theme.textPrimary)
                Text("In Zi Wei timing, each decade lights up a different palace — this one sets the stage of your present chapter.")
                    .font(AppFont.body(12))
                    .foregroundStyle(Theme.textSecondary)
                let year = Calendar.current.component(.year, from: Date())
                let yearBranch = Glossary.branch((year - 4) % 12)
                Text("\(year) activates your \(yearBranch) palace — this year's stage (太岁宫).")
                    .font(AppFont.body(12))
                    .foregroundStyle(Theme.gold.opacity(0.85))
                if let sihua = dx.siHua {
                    Text("This decade's transformations: 禄 \(sihua.lu) · 权 \(sihua.quan) · 科 \(sihua.ke) · 忌 \(sihua.ji)")
                        .font(AppFont.caption(11))
                        .foregroundStyle(Theme.gold.opacity(0.85))
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.cardSolid.opacity(0.8))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    // MARK: - 收束

    private var closingSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            GoldHairline()
            Text("A chart is not a verdict — it is a map. What you do with the terrain is still entirely yours.")
                .font(AppFont.body(13))
                .foregroundStyle(Theme.textSecondary)
                .italic()
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func labeledLine(_ mark: String, _ text: String, _ color: Color) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text(mark).foregroundStyle(color).font(AppFont.body(13, weight: .bold))
            Text(text)
                .font(AppFont.body(13))
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
