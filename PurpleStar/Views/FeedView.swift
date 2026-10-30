import SwiftUI
import UIKit

/// 发现：今日星曜 + 古籍知识 + 我的星象速览（原生 List，深靛底 + 金色点缀）
struct FeedView: View {
    @ObservedObject private var friendsStore = FriendsStore.shared

    @State private var myChart: ChartResult?
    @State private var almanacInfo: AlmanacInfo?
    @ObservedObject private var streak = StreakStore.shared
    @State private var computedFor: BirthInput?
    @State private var detail: ChartResult?
    @State private var showDetail = false
    @State private var autoOracle = false

    /// 十四主星（日更轮播用，固定顺序）
    private static let majorStars = [
        "紫微", "天机", "太阳", "武曲", "天同", "廉贞", "天府",
        "太阴", "贪狼", "巨门", "天相", "天梁", "七杀", "破军",
    ]

    var body: some View {
        NavigationStack {
            List {
                dailySignSection
                dailyFortuneSection
                almanacSection
                todayStarSection
                wisdomSection
                yourChartSection
                fullReadingSection
                oracleSection
            }
            .scrollContentBackground(.hidden)
            .background(Theme.bgBottom.ignoresSafeArea())
            .navigationTitle("Discover 发现")
            .navigationDestination(isPresented: $showDetail) {
                if let detail {
                    ChartBoardView(result: detail)
                }
            }
            .navigationDestination(isPresented: $autoOracle) {
                AskOracleView()
            }
        }
        .task { computeMyChartIfNeeded() }
        .onReceive(friendsStore.$myInput) { _ in computeMyChartIfNeeded() }
        .onReceive(NotificationCenter.default.publisher(for: Notification.Name("purpleStarOpenOracle"))) { _ in
            autoOracle = true
        }
    }

    // MARK: - 今日星曜

    private var todayStar: String {
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        return Self.majorStars[dayOfYear % Self.majorStars.count]
    }

    private var todayStarSection: some View {
        Section {
            GlassCard(padding: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(todayStar)
                            .font(AppFont.cjk(30, weight: .bold))
                            .foregroundStyle(Theme.goldBright)
                        Text(Glossary.starEN[todayStar] ?? "")
                            .font(AppFont.title(15))
                            .foregroundStyle(Theme.textPrimary)
                        Spacer()
                        Text("今日主星")
                            .font(AppFont.cjk(11))
                            .foregroundStyle(Theme.gold.opacity(0.75))
                    }
                    if let keywords = StarKeywords.keywords(for: todayStar) {
                        Text(keywords)
                            .font(AppFont.body(13))
                            .foregroundStyle(Theme.textSecondary)
                    }
                    GoldHairline().frame(width: 48)
                    Text("A fresh major star takes the throne each day — read it as a mood, not a verdict.")
                        .font(AppFont.caption(11))
                        .foregroundStyle(Theme.textTertiary)
                }
            }
            .listRowInsets(EdgeInsets(top: 6, leading: 12, bottom: 6, trailing: 12))
            .listRowBackground(Color.clear)
        } header: {
            sectionHeader("Today's Star", chinese: "今日星曜")
        }
    }

    // MARK: - 古籍知识

    private var wisdomSection: some View {
        Section {
            wisdomRow(
                term: "命宫", en: "Life Palace",
                body: "The anchor of your chart: the palace that holds your core temperament and the lens everything else is read through. When people say “what sign am I,” this is the palace they mean."
            )
            wisdomRow(
                term: "四化", en: "Four Transformations",
                body: "Each year's stem transforms four stars into four forces: 禄 Prosperity (ease and flow), 权 Power (drive and command), 科 Fame (recognition and grace), 忌 Obstacle (friction and lessons). Where they land shows where life's current bends."
            )
            wisdomRow(
                term: "大限", en: "Decade Cycles",
                body: "Your chart moves through a new palace roughly every ten years. Each decade borrows its palace's themes — a quiet stretch, a public one, a building phase — giving the chart its sense of timing."
            )
        } header: {
            sectionHeader("Wisdom from the Classics", chinese: "紫微古籍")
        }
    }

    private func wisdomRow(term: String, en: String, body: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(term)
                    .font(AppFont.cjk(17, weight: .semibold))
                    .foregroundStyle(Theme.gold)
                Text(en)
                    .font(AppFont.title(15))
                    .foregroundStyle(Theme.textPrimary)
            }
            Text(body)
                .font(AppFont.body(13))
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, 4)
    }

    // MARK: - 我的星象

    private var yourChartSection: some View {
        Section {
            if friendsStore.myInput == nil {
                Label {
                    Text("Cast your chart in the Chart tab to see insights here. 在「排盘」页排盘后可见。")
                        .font(AppFont.body(13))
                        .foregroundStyle(Theme.textSecondary)
                } icon: {
                    Image(systemName: "sparkles")
                        .foregroundStyle(Theme.textTertiary)
                }
                .padding(.vertical, 4)
            } else if let chart = myChart {
                insightRow(
                    icon: "person.crop.circle.badge.moon",
                    title: "Life Palace Identity 命宫主星",
                    value: identityLine(chart)
                )
                insightRow(
                    icon: "hourglass",
                    title: "Current Decade 当前大限",
                    value: decadeLine(chart)
                )
                Button {
                    detail = chart
                    showDetail = true
                } label: {
                    Label("Open my chart 打开我的星盘", systemImage: "square.grid.2x2.fill")
                        .font(AppFont.body(15, weight: .medium))
                        .foregroundStyle(Theme.gold)
                }
                .buttonStyle(.plain)
            } else {
                HStack(spacing: 10) {
                    ProgressView().tint(Theme.gold)
                    Text("Reading your chart… 正在排盘…")
                        .font(AppFont.body(13))
                        .foregroundStyle(Theme.textSecondary)
                }
                .padding(.vertical, 4)
            }
        } header: {
            sectionHeader("Your Chart", chinese: "你的星象")
        }
    }

    private func insightRow(icon: String, title: String, value: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 15))
                .foregroundStyle(Theme.gold.opacity(0.85))
                .frame(width: 24)
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(AppFont.caption(11, weight: .semibold))
                    .foregroundStyle(Theme.textSecondary)
                Text(value)
                    .font(AppFont.body(14))
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.vertical, 3)
    }

    private func identityLine(_ chart: ChartResult) -> String {
        guard let ming = chart.chart.palaces.first(where: { $0.isMingGong == true }),
              let star = ming.majorStars.first else {
            return "Your Life Palace carries no major star — an empty palace chart, read through borrowed stars."
        }
        let keywords = StarKeywords.keywords(for: star.name) ?? ""
        return "\(Glossary.star(star.name)) — \(keywords)"
    }

    private func decadeLine(_ chart: ChartResult) -> String {
        let c = chart.chart
        guard c.daXians.indices.contains(c.currentDaXianIndex) else {
            return "Your current decade palace is being calculated."
        }
        let dx = c.daXians[c.currentDaXianIndex]
        return "Ages \(dx.startAge)–\(dx.endAge) in the \(Glossary.palace(dx.palaceName))"
    }

    // MARK: - 社区预告

    // MARK: - 每日运势（DailyFortune 引擎）

    // MARK: - 今日黄历（lunar-javascript 宜忌）

    private var almanacSection: some View {
        Section {
            moonRow
            if let info = almanacInfo {
                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Text(info.lunarDayText ?? "")
                            .font(AppFont.cjk(15, weight: .semibold))
                            .foregroundStyle(Theme.goldBright)
                        Spacer()
                        Text("\(info.dayGanZhi ?? "")日 · \(info.zodiac ?? "")年")
                            .font(AppFont.cjk(11))
                            .foregroundStyle(Theme.textSecondary)
                    }
                    if let yi = info.yi, !yi.isEmpty {
                        almanacRow("宜", yi, Theme.jade)
                    }
                    if let ji = info.ji, !ji.isEmpty {
                        almanacRow("忌", ji, Theme.vermilion)
                    }
                }
                .padding(.vertical, 4)
                .onAppear {
                    guard almanacInfo == nil else { return }
                    DispatchQueue.global(qos: .userInitiated).async {
                        let now = Calendar.current.dateComponents([.year, .month, .day], from: Date())
                        let info = ZiweiEngine.shared.almanac(year: now.year ?? 2026, month: now.month ?? 1, day: now.day ?? 1)
                        DispatchQueue.main.async { self.almanacInfo = info }
                    }
                }
            } else {
                ProgressView()
                    .onAppear {
                        DispatchQueue.global(qos: .userInitiated).async {
                            let now = Calendar.current.dateComponents([.year, .month, .day], from: Date())
                            let info = ZiweiEngine.shared.almanac(year: now.year ?? 2026, month: now.month ?? 1, day: now.day ?? 1)
                            DispatchQueue.main.async { self.almanacInfo = info }
                        }
                    }
            }
        } header: {
            sectionHeader("Today's Almanac", chinese: "今日黄历")
        }
    }

    // MARK: - 每日一签（长按即晒）

    private var dailySignSection: some View {
        Section {
            let sign = DailySign.today()
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    SealStamp(text: "签", size: 32, rotation: -5)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(sign.rank)
                            .font(AppFont.title(15))
                            .foregroundStyle(Theme.goldBright)
                        Text("Today's Sign 每日一签")
                            .font(AppFont.caption(9))
                            .foregroundStyle(Theme.textTertiary)
                    }
                    Spacer()
                }
                Text(sign.line)
                    .font(AppFont.display(18))
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(sign.hint)
                    .font(AppFont.body(12))
                    .foregroundStyle(Theme.gold.opacity(0.9))
                    .italic()
            }
            .padding(.vertical, 6)
            .contextMenu {
                let data = renderSignPoster(sign)
                ShareLink(
                    item: PosterShareItem(data: data),
                    preview: SharePreview("Today's Sign · \(sign.rank)",
                                          image: Image(uiImage: UIImage(data: data) ?? UIImage()))
                ) {
                    Label("Share this sign 晒签", systemImage: "square.and.arrow.up")
                }
            }
        } header: {
            sectionHeader("Today's Sign", chinese: "每日一签")
        }
    }

    private func renderSignPoster(_ sign: DailySign.Sign) -> Data {
        let poster = ZStack {
            Theme.heroGradient
            VStack(spacing: 16) {
                Text("✦ Purple Star Astrology ✦")
                    .font(AppFont.cjk(13))
                    .foregroundStyle(Theme.gold.opacity(0.9))
                Text(sign.rank)
                    .font(AppFont.title(20))
                    .foregroundStyle(Theme.goldBright)
                Text(sign.line)
                    .font(AppFont.display(24))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.center)
                Text(sign.hint)
                    .font(AppFont.body(14))
                    .foregroundStyle(Theme.gold.opacity(0.9))
                    .italic()
                Text("紫微斗数 · 每日一签")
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

    private func renderFortunePoster(_ fortune: DailyFortune) -> Data {
        let poster = ZStack {
            Theme.heroGradient
            VStack(spacing: 16) {
                Text("✦ Purple Star Astrology ✦")
                    .font(AppFont.cjk(13))
                    .foregroundStyle(Theme.gold.opacity(0.9))
                Text(fortune.theme)
                    .font(AppFont.display(28))
                    .foregroundStyle(Color(hex: "F2D9A0"))
                    .multilineTextAlignment(.center)
                Text(fortune.focusArea)
                    .font(AppFont.body(13))
                    .foregroundStyle(Theme.gold.opacity(0.85))
                Text(fortune.guidance)
                    .font(AppFont.body(15))
                    .foregroundStyle(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
                Text("✦ " + fortune.luckyLine)
                    .font(AppFont.body(13))
                    .foregroundStyle(Theme.gold.opacity(0.9))
                Text("紫微斗数 · 每日运势")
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

    // MARK: - 日运卡尾区：幸运色 / 当前时辰 / 打卡 streak

    private var todayFooter: some View {
        let color = TodayContext.luckyColor()
        let branch = TodayContext.currentHourBranch()
        return VStack(alignment: .leading, spacing: 10) {
            GoldHairline()
            HStack(spacing: 12) {
                Label(color.name, systemImage: "paintpalette.fill")
                    .font(AppFont.caption(11))
                    .foregroundStyle(Theme.gold.opacity(0.9))
                Spacer()
                Label("\(branch.zh)时 · \(branch.en)", systemImage: "clock.fill")
                    .font(AppFont.caption(11))
                    .foregroundStyle(Theme.gold.opacity(0.9))
            }
            Button {
                withAnimation(.easeOut(duration: 0.25)) {
                    streak.toggleToday()
                }
            } label: {
                HStack {
                    Image(systemName: streak.isCheckedToday ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(streak.isCheckedToday ? Theme.jade : Theme.gold)
                    Text(streak.isCheckedToday ? "Done today 今日已修炼" : "Mark practice done 今日修炼打卡")
                        .foregroundStyle(Theme.textPrimary)
                    Spacer()
                    if streak.currentStreak > 0 && streak.currentStreak < 7 {
                        Text("\(streak.currentStreak)/7 days · \(7 - streak.currentStreak) more for your Weekly Reading")
                            .font(AppFont.caption(9))
                            .foregroundStyle(Theme.gold.opacity(0.7))
                    } else if streak.currentStreak >= 7 {
                        Label("Weekly Reading unlocked 本周详批已解锁", systemImage: "lock.open")
                            .font(AppFont.caption(10))
                            .foregroundStyle(Theme.jade)
                    }
                    if streak.currentStreak > 0 {
                        Text("\(streak.currentStreak)-day streak")
                            .font(AppFont.mono(11))
                            .foregroundStyle(Theme.goldBright)
                    }
                }
                .font(AppFont.body(13))
                .padding(.vertical, 10)
                .padding(.horizontal, 12)
                .background(Theme.gold.opacity(streak.isCheckedToday ? 0.12 : 0.06))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            .buttonStyle(.plain)
        }
    }

    private var moonRow: some View {
        let moon = MoonPhase.today()
        return HStack(spacing: 10) {
            Text(moon.symbol)
                .font(AppFont.title(22))
            VStack(alignment: .leading, spacing: 2) {
                Text("\(moon.name) · \(moon.zh)")
                    .font(AppFont.body(13, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                Text(moon.meaning)
                    .font(AppFont.caption(10))
                    .foregroundStyle(Theme.textSecondary)
                    .lineLimit(2)
            }
        }
        .padding(.vertical, 2)
    }

    private func almanacRow(_ label: String, _ items: [String], _ color: Color) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text(label)
                .font(AppFont.cjk(13, weight: .bold))
                .foregroundStyle(color)
                .frame(width: 20)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(items, id: \.self) { item in
                        Text(item)
                            .font(AppFont.cjk(11))
                            .foregroundStyle(Theme.textSecondary)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(color.opacity(0.12))
                            .clipShape(Capsule())
                    }
                }
            }
        }
    }

    // MARK: - 问事入口

    private var oracleSection: some View {
        Section {
            NavigationLink {
                AskOracleView()
            } label: {
                Label("Ask the Oracle 问事求签", systemImage: "moon.stars")
                    .foregroundStyle(Theme.textPrimary)
            }
            NavigationLink {
                PredictionJournalView()
            } label: {
                Label("Prediction Journal 预言日志", systemImage: "checkmark.seal")
                    .foregroundStyle(Theme.textPrimary)
            }
            NavigationLink {
                AIChatView()
            } label: {
                Label("Ask the Stars (AI) 星语", systemImage: "sparkles")
                    .foregroundStyle(Theme.textPrimary)
            }
        }
    }

    private var dailyFortuneSection: some View {
        Section {
            if let input = friendsStore.myInput {
                let fortune = DailyFortuneEngine.fortune(birth: input, date: Date())
                VStack(alignment: .leading, spacing: 8) {
                    Text(fortune.theme)
                        .font(AppFont.display(20))
                        .foregroundStyle(Theme.goldBright)
                    Text(fortune.focusArea)
                        .font(AppFont.caption(11, weight: .semibold))
                        .foregroundStyle(Theme.gold)
                    Text(fortune.guidance)
                        .font(AppFont.body(13))
                        .foregroundStyle(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("✦ " + fortune.luckyLine)
                        .font(AppFont.caption(11))
                        .foregroundStyle(Theme.gold.opacity(0.85))
                    Text(fortune.reflectionQuestion)
                        .font(AppFont.body(12))
                        .foregroundStyle(Theme.gold.opacity(0.8))
                        .italic()
                }
                .padding(.vertical, 6)
                .contextMenu {
                    let data = renderFortunePoster(fortune)
                    ShareLink(
                        item: PosterShareItem(data: data),
                        preview: SharePreview("Today · \(fortune.theme)",
                                              image: Image(uiImage: UIImage(data: data) ?? UIImage()))
                    ) {
                        Label("Share today's fortune 晒今日运势", systemImage: "square.and.arrow.up")
                    }
                }
            } else {
                Text("Cast your chart to unlock your daily reading.")
                    .foregroundStyle(Theme.textSecondary)
            }
            todayFooter
        } header: {
            sectionHeader("Your Daily Reading", chinese: "每日运势")
        }
    }

    // MARK: - 全盘解读入口

    private var fullReadingSection: some View {
        Section {
            if let input = friendsStore.myInput {
                NavigationLink {
                    ReadingView(birth: input)
                } label: {
                    Label("My Full Reading 个人全盘解读", systemImage: "book.pages")
                        .foregroundStyle(Theme.textPrimary)
                }
            }
        }
    }


    // MARK: - 通用

    private func sectionHeader(_ english: String, chinese: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(english)
                .font(AppFont.title(15))
                .foregroundStyle(Theme.textPrimary)
            Text(chinese)
                .font(AppFont.cjk(12))
                .foregroundStyle(Theme.gold.opacity(0.85))
        }
        .textCase(nil)
    }

    // MARK: - 后台排盘

    private func computeMyChartIfNeeded() {
        guard let input = friendsStore.myInput, input != computedFor else { return }
        computedFor = input
        myChart = nil
        DispatchQueue.global(qos: .userInitiated).async {
            let result = try? ZiweiEngine.shared.generate(input)
            DispatchQueue.main.async {
                if computedFor == input {
                    myChart = result
                }
            }
        }
    }
}
