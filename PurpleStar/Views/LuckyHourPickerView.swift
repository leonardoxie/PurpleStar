import SwiftUI

/// 吉时选择器 · Lucky Hour Picker —— 「今天几点发消息/提加薪/开工？」
/// 12 时辰黄黑道值神 + 时辰宜忌，来自黄历体系（lunar-javascript）。
struct LuckyHourPickerView: View {
    @State private var result: HourFortune?
    @State private var selected: HourInfo?

    var body: some View {
        ZStack {
            CosmicBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    if let result {
                        bestHoursCard(result)
                        hourList(result)
                    } else {
                        ProgressView("Consulting the almanac… 正在查阅黄历…")
                            .tint(Theme.gold)
                            .padding(.top, 60)
                    }
                    Spacer(minLength: 30)
                }
                .padding(16)
            }
        }
        .navigationTitle("Lucky Hours 吉时")
        .navigationBarTitleDisplayMode(.inline)
        .task { load() }
        .sheet(item: $selected) { hour in
            hourDetail(hour)
        }
    }

    // MARK: - 加载

    private func load() {
        guard result == nil else { return }
        DispatchQueue.global(qos: .userInitiated).async {
            let now = Calendar.current.dateComponents([.year, .month, .day], from: Date())
            let r = ZiweiEngine.shared.hourFortune(year: now.year ?? 2026, month: now.month ?? 1, day: now.day ?? 1)
            DispatchQueue.main.async { self.result = r }
        }
    }

    // MARK: - 头部

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("When to act today")
                .font(AppFont.display(24))
                .foregroundStyle(Theme.goldBright)
            Text("黄黑道十二值神 · The almanac's twelve guardians rate every hour.")
                .font(AppFont.cjk(11))
                .foregroundStyle(Theme.gold.opacity(0.8))
        }
    }

    // MARK: - 吉时汇总卡

    private func bestHoursCard(_ result: HourFortune) -> some View {
        let lucky = (result.hours ?? []).filter { $0.luck == "吉" }
        return VStack(alignment: .leading, spacing: 10) {
            Label("Today's best hours 今日吉时", systemImage: "sparkles")
                .font(AppFont.title(14))
                .foregroundStyle(Theme.goldBright)
            if lucky.isEmpty {
                Text("No strong hours today — move gently and double-check details. 今日无大吉时，宜稳不宜急。")
                    .font(AppFont.body(12))
                    .foregroundStyle(Theme.textSecondary)
            } else {
                GoldChipFlow(items: lucky.map { "\($0.branch) \($0.range)" })
            }
            Text("Best windows for messages, proposals, new starts. 宜发消息/提加薪/开工。")
                .font(AppFont.caption(10))
                .foregroundStyle(Theme.textTertiary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.cardSolid.opacity(0.85))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    // MARK: - 12 时辰列表

    private func hourList(_ result: HourFortune) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("All 12 hours 十二时辰")
                .font(AppFont.title(15))
                .foregroundStyle(Theme.gold)

            ForEach(result.hours ?? [], id: \.branch) { hour in
                Button {
                    selected = hour
                } label: {
                    HStack(spacing: 12) {
                        Text(hour.branch)
                            .font(AppFont.cjk(18, weight: .bold))
                            .foregroundStyle(Theme.goldBright)
                            .frame(width: 30)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(hour.range)
                                .font(AppFont.mono(12))
                                .foregroundStyle(Theme.textPrimary)
                            Text(hour.tianShen + " 值神")
                                .font(AppFont.cjk(10))
                                .foregroundStyle(Theme.textSecondary)
                        }
                        Spacer()
                        luckBadge(hour.luck)
                        Image(systemName: "chevron.right")
                            .font(AppFont.caption(9))
                            .foregroundStyle(Theme.textTertiary)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(Theme.cardSolid.opacity(0.7))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func luckBadge(_ luck: String) -> some View {
        let color: Color = luck == "吉" ? Theme.jade : (luck == "凶" ? Theme.vermilion : Theme.textSecondary)
        return Text(luck == "吉" ? "Auspicious 吉" : (luck == "凶" ? "Inauspicious 凶" : "Neutral 平"))
            .font(AppFont.caption(10, weight: .semibold))
            .foregroundStyle(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color.opacity(0.15))
            .clipShape(Capsule())
    }

    // MARK: - 时辰详情

    private func hourDetail(_ hour: HourInfo) -> some View {
        ZStack {
            CosmicBackground()
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Text(hour.branch + "时")
                            .font(AppFont.display(34))
                            .foregroundStyle(Theme.goldBright)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(hour.range)
                                .font(AppFont.mono(13))
                                .foregroundStyle(Theme.textPrimary)
                            Text(hour.tianShen + " 值神 · " + (hour.luck == "吉" ? "黄道吉时" : hour.luck == "凶" ? "黑道凶时" : "平平"))
                                .font(AppFont.cjk(12))
                                .foregroundStyle(Theme.textSecondary)
                        }
                        Spacer()
                    }
                    GoldHairline()

                    if let yi = hour.yi, !yi.isEmpty {
                        hourCard("宜 Favorable", yi, Theme.jade)
                    }
                    if let ji = hour.ji, !ji.isEmpty {
                        hourCard("忌 Avoid", ji, Theme.vermilion)
                    }

                    Text("Traditional practice: 青龙/明堂/金匮/宝光/玉堂/司命为黄道吉神；白虎/天牢/玄武/朱雀/勾陈/天刑为黑道凶神。")
                        .font(AppFont.caption(10))
                        .foregroundStyle(Theme.textTertiary)
                        .fixedSize(horizontal: false, vertical: true)

                    Spacer(minLength: 30)
                }
                .padding(20)
            }
        }
        .presentationDetents([.medium])
    }

    private func hourCard(_ title: String, _ items: [String], _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(AppFont.title(14))
                .foregroundStyle(color)
            Text(items.joined(separator: " · "))
                .font(AppFont.body(13))
                .foregroundStyle(Theme.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(color.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

// MARK: - 简易流式标签布局

struct GoldChipFlow: View {
    let items: [String]

    var body: some View {
        FlexibleWrap(items: items) { text in
            Text(text)
                .font(AppFont.mono(11))
                .foregroundStyle(Theme.bgTop)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Theme.goldGradient)
                .clipShape(Capsule())
        }
    }
}

/// 轻量换行容器（iOS16 Layout）
struct FlexibleWrap<Data: RandomAccessCollection, Content: View>: View where Data.Element: Hashable {
    let items: Data
    let content: (Data.Element) -> Content

    var body: some View {
        GoldWrapLayout {
            ForEach(Array(items), id: \.self) { item in
                content(item)
            }
        }
    }
}

struct GoldWrapLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        layout(proposal: proposal, subviews: subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = layout(proposal: proposal, subviews: subviews)
        for (index, position) in result.positions.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y),
                                  proposal: .unspecified)
        }
    }

    private func layout(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, positions: [CGPoint]) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var x: CGFloat = 0, y: CGFloat = 0, rowHeight: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth, x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        return (CGSize(width: maxWidth == .infinity ? x : maxWidth, height: y + rowHeight), positions)
    }
}

#Preview {
    NavigationStack { LuckyHourPickerView() }
        .preferredColorScheme(.dark)
}
