import SwiftUI

/// 帝王星图：外圈十二宫（巳午未申 / 辰·酉 / 卯·戌 / 寅丑子亥），
/// 正中 2×2 为罗盘中宫。金色发丝网格压在宇宙背景上。
struct ChartBoardView: View {
    let result: ChartResult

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
                    metaHeader
                    board
                    twinAndPatternsSection
                    daxianStrip
                    Text("Free during our launch period — until Dec 31, 2026 · 限时免费")
                        .font(AppFont.caption(10, weight: .regular))
                        .foregroundStyle(Theme.textTertiary)
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 2)
                    Spacer(minLength: 30)
                }
                .padding(.horizontal, 10)
                .padding(.top, 10)
            }
        }
        .navigationTitle("命盘 Chart")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - 顶部元信息

    private var metaHeader: some View {
        GlassCard(padding: 14) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    if let birth = chart.birthInfo {
                        Text(birth.name ?? (birth.gender == "male" ? "Male 男" : "Female 女"))
                            .font(AppFont.title(16))
                            .foregroundColor(Theme.textPrimary)
                        Text("\(birth.year)-\(pad(birth.month))-\(pad(birth.day))")
                            .font(AppFont.mono(11))
                            .foregroundColor(Theme.textSecondary)
                    }
                    Spacer()
                    if let yin = chart.yinYangGender {
                        ChipBadge(text: yin, highlighted: true)
                    }
                }

                GoldHairline()

                HStack(spacing: 14) {
                    if let solar = result.meta.solar, solar.corrected {
                        VStack(alignment: .leading, spacing: 1) {
                            Text("True Solar Time")
                                .font(AppFont.caption(9))
                                .foregroundColor(Theme.textTertiary)
                            Text("\(solar.trueSolarClock)  Δ\(String(format: "%.1f", solar.totalCorrectionMinutes)) min")
                                .font(AppFont.mono(10))
                                .foregroundColor(Theme.gold)
                        }
                    }
                    if result.meta.dayOffset != 0 {
                        VStack(alignment: .leading, spacing: 1) {
                            Text("Late Zi Hour")
                                .font(AppFont.caption(9))
                                .foregroundColor(Theme.textTertiary)
                            Text("charted on next day 晚子时按次日")
                                .font(AppFont.caption(9))
                                .foregroundColor(Theme.gold.opacity(0.85))
                        }
                    }
                    Spacer()
                }
            }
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
                StarTwinView(result: result)
            } label: {
                HStack(spacing: 12) {
                    Text("✦")
                        .font(AppFont.title(18))
                        .foregroundColor(Theme.gold)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Find Your Star Twin")
                            .font(AppFont.title(16))
                            .foregroundColor(Theme.textPrimary)
                        Text("和名人共享同一个命宫主星 · 名人同盘")
                            .font(AppFont.cjk(10))
                            .foregroundColor(Theme.gold.opacity(0.8))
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
                ReadingView(chartResult: result)
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "book.pages.fill")
                        .font(AppFont.title(16))
                        .foregroundColor(Theme.gold)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("My Full Reading")
                            .font(AppFont.title(16))
                            .foregroundColor(Theme.textPrimary)
                        Text("个人全盘解读 · 性格/领域/大限")
                            .font(AppFont.cjk(10))
                            .foregroundColor(Theme.gold.opacity(0.8))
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
            HStack(spacing: 10) {
                Text("Decade Cycles")
                    .font(AppFont.title(15))
                    .foregroundColor(Theme.textPrimary)
                Text("大限")
                    .font(AppFont.cjk(11))
                    .foregroundColor(Theme.gold.opacity(0.85))
                Spacer()
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Array(chart.daXians.enumerated()), id: \.offset) { index, dx in
                        DaXianChip(daxian: dx, isCurrent: index == chart.currentDaXianIndex)
                    }
                }
                .padding(.vertical, 2)
            }
        }
        .padding(.horizontal, 4)
    }

    // MARK: - Helpers

    private func pad(_ n: Int) -> String { String(format: "%02d", n) }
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
#endif

#Preview {
    NavigationStack {
        ChartBoardView(result: PreviewData.sample)
    }
    .preferredColorScheme(.dark)
}
