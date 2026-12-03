import SwiftUI

/// 帝王星图：外圈十二宫（巳午未申 / 辰·酉 / 卯·戌 / 寅丑子亥），
/// 正中 2×2 为罗盘中宫。金色发丝网格压在宇宙背景上。
struct ChartBoardView: View {
    let result: ChartResult
    @Environment(\.locale) private var locale

    private var chart: ZiweiChart { result.chart }

    /// branch index → 网格坐标（row, col），4×4
    private let gridMap: [Int: (row: Int, col: Int)] = [
        5: (0, 0), 6: (0, 1), 7: (0, 2), 8: (0, 3),
        4: (1, 0), 9: (1, 3),
        3: (2, 0), 10: (2, 3),
        2: (3, 0), 1: (3, 1), 0: (3, 2), 11: (3, 3),
    ]

    var body: some View {
        ZStack {
            CosmicBackground()

            ScrollView {
                VStack(spacing: 12) {
                    if chart.birthInfo != nil || chart.yinYangGender != nil || result.meta.solar?.corrected == true || result.meta.dayOffset != 0 {
                        metaHeader
                    }
                    chartGuide
                    board
                    twinAndPatternsSection
                    daxianStrip

                    Spacer(minLength: 30)
                }
                .padding(.horizontal, 10)
                .padding(.top, 10)
            }
        }
        .navigationTitle("Birth Chart")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var chartGuide: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text("How to read your chart")
                .font(AppFont.title(16))
                .foregroundStyle(Theme.textPrimary)
                .accessibilityAddTraits(.isHeader)
            Text("In Zi Wei Dou Shu, each box is a palace, or an area of life. Start with the Life Palace (命) for a reading about temperament, or tap any palace to explore its stars.")
                .font(AppFont.body(13))
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 4)
    }

    // MARK: - 顶部元信息

    private var metaHeader: some View {
        GlassCard(padding: 14) {
            VStack(alignment: .leading, spacing: 6) {
                if let birth = chart.birthInfo {
                    Text(birth.name ?? String(localized: "Birth details"))
                        .font(AppFont.title(16))
                        .foregroundStyle(Theme.textPrimary)
                    Text("Birth date: \(birthDateLabel(birth))")
                }
                if let solar = result.meta.solar, solar.corrected {
                    let correction = solar.totalCorrectionMinutes.formatted(.number.precision(.fractionLength(1)).sign(strategy: .always()).locale(locale))
                    Text("True solar time: \(solar.trueSolarClock) (\(correction) min)")
                }
                if result.meta.dayOffset != 0 {
                    let date = result.meta.chartDate
                    Text("Date used for the chart: \(dateLabel(year: date.year, month: date.month, day: date.day))")
                }
                if let yin = chart.yinYangGender {
                    Text(yinYangLabel(yin))
                }
            }
            .font(AppFont.caption(12))
            .foregroundStyle(Theme.textSecondary)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: - 十二宫盘面（LazyVGrid 4 列 + 中宫 2×2 覆盖层）

    private var board: some View {
        ZStack {
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: 2), count: 4),
                spacing: 2
            ) {
                ForEach(0..<16, id: \.self) { index in
                    cellFor(row: index / 4, col: index % 4)
                }
            }

            // 中宫：正中 2×2 的统一罗盘面板
            GeometryReader { geo in
                CenterCompassPanel(chart: chart)
                    .frame(
                        width: geo.size.width / 2 - 1,
                        height: geo.size.height / 2 - 1
                    )
                    .position(x: geo.size.width / 2, y: geo.size.height / 2)
            }
            .allowsHitTesting(false)
        }
        .onAppear { boardRevealed = true }
        .padding(5)
        .background(Theme.gold.opacity(0.18))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .padding(.horizontal, 2)
    }

    @ViewBuilder
    private func cellFor(row: Int, col: Int) -> some View {
        if let branch = gridMap.first(where: { $0.value.row == row && $0.value.col == col })?.key,
           let palace = chart.palace(atBranch: branch) {
            NavigationLink {
                PalaceDetailView(palace: palace, chart: chart)
            } label: {
                PalaceCellView(palace: palace)
            }
            .buttonStyle(.plain)
            .accessibilityHint(Text("Opens the palace reading"))
            .opacity(boardRevealed ? 1 : 0)
            .offset(y: boardRevealed ? 0 : 12)
            .animation(.easeOut(duration: 0.5).delay(Double(row + col) * 0.07), value: boardRevealed)
        } else {
            // 中宫 2×2 占位（被覆盖层接管视觉）
            Color.clear.frame(minHeight: 112)
        }
    }

    // MARK: - Star Twin 入口 + 格局卡

    private var twinAndPatternsSection: some View {
        VStack(spacing: 12) {
            NavigationLink {
                ReadingView(chartResult: result)
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "book.pages")
                        .font(AppFont.title(16))
                        .foregroundColor(Theme.gold)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("My Full Reading")
                            .font(AppFont.title(16))
                            .foregroundColor(Theme.textPrimary)
                        Text("See how your palaces, stars, and decade cycles fit together.")
                            .font(AppFont.caption(12))
                            .foregroundColor(Theme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(AppFont.caption(12))
                        .foregroundColor(Theme.textTertiary)
                }
                .padding(14)
                .background(Theme.cardSolid.opacity(0.85))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Theme.gold.opacity(0.3), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .buttonStyle(.plain)

            NavigationLink {
                StarTwinView(result: result)
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "person.2")
                        .font(AppFont.title(16))
                        .foregroundColor(Theme.gold)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Find Your Star Twin")
                            .font(AppFont.title(16))
                            .foregroundColor(Theme.textPrimary)
                        Text("See who shares a major star in your Life Palace.")
                            .font(AppFont.caption(12))
                            .foregroundColor(Theme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(AppFont.caption(12))
                        .foregroundColor(Theme.textTertiary)
                }
                .padding(14)
                .background(Theme.cardSolid.opacity(0.85))
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(Theme.gold.opacity(0.3), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            .buttonStyle(.plain)

            if let patterns = loadedPatterns {
                PatternsCard(patterns: patterns.patterns ?? [],
                             mingSummary: patterns.mingSummary)
            }
        }
        .padding(.horizontal, 4)
        .task { loadPatterns() }
    }

    @State private var boardRevealed = false
    @State private var loadedPatterns: PatternsResult?

    private func loadPatterns() {
        guard loadedPatterns == nil, let birth = chart.birthInfo else { return }
        DispatchQueue.global(qos: .userInitiated).async {
            if let p = try? ZiweiEngine.shared.detectPatterns(birth: birth) {
                DispatchQueue.main.async { self.loadedPatterns = p }
            }
        }
    }

    // MARK: - 大限时间线

    private var daxianStrip: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Decade Cycles")
                .font(AppFont.title(15))
                .foregroundColor(Theme.textPrimary)
                .accessibilityAddTraits(.isHeader)
            Text("Each cycle brings one palace into focus for ten years. The ranges use traditional age reckoning, which starts at one rather than zero.")
                .font(AppFont.body(13))
                .foregroundStyle(Theme.textSecondary)

            ScrollView(.horizontal) {
                HStack(spacing: 8) {
                    ForEach(Array(chart.daXians.enumerated()), id: \.offset) { index, dx in
                        cycleTile(dx, isCurrent: index == chart.currentDaXianIndex)
                    }
                }
                .padding(.vertical, 2)
            }
        }
        .padding(.horizontal, 4)
    }

    // MARK: - Helpers

    private func cycleTile(_ cycle: DaXian, isCurrent: Bool) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(Glossary.palaceEN[cycle.palaceName] ?? cycle.palaceName)
                .font(AppFont.caption(12, weight: .semibold))
            Text("Ages \(cycle.startAge)–\(cycle.endAge)")
                .font(AppFont.caption(11))
                .monospacedDigit()
            if isCurrent {
                Text("Current cycle")
                    .font(AppFont.caption(11, weight: .semibold))
            }
        }
        .foregroundStyle(isCurrent ? Theme.goldBright : Theme.textSecondary)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(isCurrent ? Theme.gold.opacity(0.13) : Theme.cardSolid, in: RoundedRectangle(cornerRadius: 8))
        .accessibilityElement(children: .combine)
    }

    private func birthDateLabel(_ birth: BirthInfo) -> String {
        dateLabel(
            year: birth.origInput?.year ?? birth.year,
            month: birth.origInput?.month ?? birth.month,
            day: birth.origInput?.day ?? birth.day
        )
    }

    private func dateLabel(year: Int, month: Int, day: Int) -> String {
        var calendar = Calendar(identifier: .gregorian)
        let utc = TimeZone(secondsFromGMT: 0) ?? .current
        calendar.timeZone = utc
        guard let date = calendar.date(from: DateComponents(year: year, month: month, day: day)) else {
            return "\(year)-\(month)-\(day)"
        }
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.calendar = calendar
        formatter.timeZone = utc
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }

    private func yinYangLabel(_ value: String) -> String {
        switch value {
        case "阳男": return String(localized: "Yang male")
        case "阴男": return String(localized: "Yin male")
        case "阳女": return String(localized: "Yang female")
        case "阴女": return String(localized: "Yin female")
        default: return value
        }
    }
}

// MARK: - 预览样例（PalaceDetailView 的预览也引用此枚举，勿移动/删除）

#if DEBUG
enum PreviewData {
    static var sample: ChartResult {
        let input = BirthInput(
            year: 1990, month: 5, day: 9, clockHour: 23, clockMinute: 55,
            gender: "male", unknownTime: nil, longitude: 116.4, utcOffsetMinutes: 480,
            leapMonth: nil, name: "Demo", province: nil, city: "Beijing 北京"
        )
        return try! ZiweiEngine.shared.generate(input)
    }
}

#Preview {
    NavigationStack {
        ChartBoardView(result: PreviewData.sample)
    }
    .preferredColorScheme(.dark)
}
#endif
