import SwiftUI

/// 单宫详情 —— 「Imperial Night」编辑杂志式排版。
/// 英文叙事为主，中文（宫名/干支/四化）作文化点缀。
struct PalaceDetailView: View {
    let palace: Palace
    let chart: ZiweiChart

    /// Glossary.palace 输出形如「命宫 · Life Palace」，拆为 中文 + 英文 两段
    private var palaceTitleEN: String {
        let full = Glossary.palace(palace.name)
        return full.components(separatedBy: " · ").last ?? full
    }
    private var palaceTitleZH: String {
        palace.name
    }

    var body: some View {
        ZStack {
            CosmicBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    header
                    palaceReadingSection
                    if palace.isEmpty == true { borrowedSection }
                    starSection("Major Stars", "主星", palace.majorStars)
                    starSection("Minor Stars", "辅星", palace.minorStars)
                    starSection("Sha Stars", "煞星", palace.shaStars)
                    if let selfSihua = palace.selfSihua, !selfSihua.isEmpty {
                        selfSihuaSection(selfSihua)
                    }
                    daxianSection
                    Spacer(minLength: 36)
                }
                .padding(.horizontal, 18)
                .padding(.top, 12)
            }
        }
        .navigationTitle(palace.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Header（杂志开篇卡）

    private var header: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        // 中文宫名（CJK serif 小注）
                        Text(palaceTitleZH)
                            .font(AppFont.cjk(15, weight: .medium))
                            .foregroundColor(Theme.gold.opacity(0.85))

                        // 英文大标题（serif display）
                        Text(palaceTitleEN)
                            .font(AppFont.display(32))
                            .foregroundColor(Theme.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)

                        GoldHairline()
                            .frame(width: 72)
                    }

                    Spacer(minLength: 12)

                    // 命宫 / 身宫 印章
                    if palace.isMingGong == true {
                        SealStamp(text: "命", size: 44)
                    }
                    if palace.isShenGong == true {
                        SealStamp(text: "身", size: 44, rotation: 4)
                    }
                }

                // 干支 / 对宫 / 大限年龄 —— 胶囊徽章一排
                FlowChipsView(chips: headerChips)
            }
        }
    }

    private var headerChips: [(String, Bool)] {
        var chips: [(String, Bool)] = []
        let ganzhi = "\(Glossary.stem(palace.stem))\(Glossary.branch(palace.branch))"
        chips.append((ganzhi, true))
        if palace.isMingGong == true { chips.append(("命宫 · Life", true)) }
        if palace.isShenGong == true { chips.append(("身宫 · Body", true)) }
        if let opposite = palace.oppositeBranch {
            chips.append(("对宫 · \(Glossary.branch(opposite))", false))
        }
        if let ages = palace.daXianAge, ages.count == 2 {
            chips.append(("大限 Ages \(ages[0])–\(ages[1])", false))
        }
        return chips
    }

    // MARK: - 空宫 / 借星

    private var borrowedSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(english: "An Empty Palace", chinese: "空宫")
                Text("This palace holds no major stars of its own. By tradition it borrows the major stars from \(palace.borrowedFromName.map { Glossary.palace($0) } ?? "the opposite palace") — read them here, with reduced weight.")
                    .font(AppFont.body(14))
                    .foregroundColor(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                if let borrowed = palace.borrowedStars, !borrowed.isEmpty {
                    Text(borrowed.map { Glossary.star($0) }.joined(separator: "  ·  "))
                        .font(AppFont.body(13, weight: .medium))
                        .foregroundColor(Theme.gold)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    // MARK: - 星曜章节

    private func starSection(_ titleEN: String, _ titleZH: String, _ stars: [Star]) -> some View {
        Group {
            if !stars.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    SectionHeader(english: titleEN, chinese: titleZH)
                    GlassCard(padding: 6) {
                        VStack(alignment: .leading, spacing: 0) {
                            ForEach(Array(stars.enumerated()), id: \.offset) { index, star in
                                starRow(star)
                                if index < stars.count - 1 {
                                    GoldHairline()
                                        .opacity(0.4)
                                        .padding(.leading, 14)
                                }
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
        }
    }

    // MARK: - 宫位总论（PalaceReadings 内容层）

    private var palaceReadingSection: some View {
        Group {
            if let reading = PalaceReadings.reading(palace.name) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("About this Palace 宫位总论")
                        .font(AppFont.title(16))
                        .foregroundColor(Theme.gold)
                    Text(reading.domain)
                        .font(AppFont.body(14))
                        .foregroundColor(Theme.textPrimary)
                        .lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(reading.howToRead)
                        .font(AppFont.body(12))
                        .foregroundColor(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(reading.question)
                        .font(AppFont.body(12))
                        .foregroundColor(Theme.gold.opacity(0.85))
                        .italic()
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(14)
                .background(Theme.cardSolid.opacity(0.85))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            }
        }
    }

    private func starRow(_ star: Star) -> some View {
        NavigationLink {
            StarDetailView(starName: star.name)
        } label: {
            starRowContent(star)
        }
        .buttonStyle(.plain)
    }

    private func starRowContent(_ star: Star) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(Glossary.star(star.name))
                    .font(AppFont.title(16))
                    .foregroundColor(Theme.textPrimary)
                Spacer(minLength: 8)
                if let raw = star.brightnessRaw {
                    BrightnessBadge(raw: raw)
                }
                if let hua = star.siHuaMark {
                    SiHuaBadge(hua: hua)
                }
            }

            if let keywords = StarKeywords.keywords(for: star.name) {
                Text(keywords)
                    .font(AppFont.caption(12, weight: .regular))
                    .foregroundColor(Theme.gold.opacity(0.9))
                    .fixedSize(horizontal: false, vertical: true)
            }

            if let note = MinorStarNotes.note(star.name) {
                Text(note)
                    .font(AppFont.body(11))
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
    }

    // MARK: - 宫干自化

    private func selfSihuaSection(_ marks: [SelfSihuaMark]) -> some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(english: "Self Transformation", chinese: "宫干自化")

                Text("The palace's own stem sends its Four Transformations out — and they land back inside this very palace. A core mechanism of the Ni Hai-Sha school.")
                    .font(AppFont.body(13))
                    .foregroundColor(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)

                GoldHairline().frame(width: 120)

                ForEach(Array(marks.enumerated()), id: \.offset) { _, mark in
                    HStack(spacing: 8) {
                        Text("\(mark.starName) 自化\(mark.siHua)")
                            .font(AppFont.cjk(14, weight: .medium))
                            .foregroundColor(Theme.textPrimary)
                        SiHuaBadge(hua: mark.siHua)
                        Spacer()
                        Text(Glossary.sihuaEN[mark.siHua] ?? "")
                            .font(AppFont.caption(11))
                            .foregroundColor(Theme.textTertiary)
                    }
                }
            }
        }
    }

    // MARK: - 大限

    private var daxianSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(english: "Decade Cycles", chinese: "大限")

                Text("Each palace governs a ten-year span of life. The transformations below color those years.")
                    .font(AppFont.body(13))
                    .foregroundColor(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)

                GoldHairline().frame(width: 120)

                ForEach(Array(chart.daXians.enumerated()), id: \.offset) { index, dx in
                    if dx.palaceBranch == palace.branch {
                        daxianRow(index: index, dx: dx)
                        if index != chart.daXians.count - 1 {
                            GoldHairline().opacity(0.35)
                        }
                    }
                }
            }
        }
    }

    private func daxianRow(index: Int, dx: DaXian) -> some View {
        let isCurrent = index == chart.currentDaXianIndex
        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Text("\(dx.startAge)–\(dx.endAge)")
                    .font(AppFont.mono(15, weight: .semibold))
                    .foregroundColor(isCurrent ? Theme.goldBright : Theme.textPrimary)
                Text("ages")
                    .font(AppFont.caption(11))
                    .foregroundColor(Theme.textTertiary)
                if isCurrent {
                    ChipBadge(text: "CURRENT · 当前", highlighted: true, color: Theme.gold)
                }
                Spacer()
            }

            if let sihua = dx.siHua {
                HStack(spacing: 6) {
                    sihuaStarTag("禄", sihua.lu)
                    sihuaStarTag("权", sihua.quan)
                    sihuaStarTag("科", sihua.ke)
                    sihuaStarTag("忌", sihua.ji)
                    Spacer()
                }
            }
        }
        .padding(.vertical, 4)
    }

    /// 大限四化小签：四化字着色 + 星名
    private func sihuaStarTag(_ hua: String, _ star: String) -> some View {
        HStack(spacing: 4) {
            Text(hua)
                .font(AppFont.cjk(12, weight: .bold))
                .foregroundColor(Theme.sihuaColor(hua))
            Text(Glossary.star(star))
                .font(AppFont.caption(11, weight: .regular))
                .foregroundColor(Theme.textSecondary)
                .lineLimit(1)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Theme.sihuaColor(hua).opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
    }
}

// MARK: - 徽章流式布局

/// 简易换行流式布局（iOS 16+ Layout 协议），排布头部胶囊徽章
private struct FlowChipsView: View {
    var chips: [(String, Bool)]

    var body: some View {
        FlowChipsLayout {
            ForEach(Array(chips.enumerated()), id: \.offset) { _, chip in
                ChipBadge(text: chip.0, highlighted: chip.1, color: Theme.gold)
            }
        }
    }
}

/// 只负责布局的 Layout（子视图由 ViewBuilder 提供）
private struct FlowChipsLayout: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        layout(proposal: proposal, subviews: subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = layout(proposal: proposal, subviews: subviews)
        for (index, position) in result.positions.enumerated() where index < subviews.count {
            subviews[index].place(
                at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y),
                proposal: ProposedViewSize(result.sizes[index])
            )
        }
    }

    private func layout(proposal: ProposedViewSize, subviews: Subviews) -> (size: CGSize, positions: [CGPoint], sizes: [CGSize]) {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var sizes: [CGSize] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var totalWidth: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            sizes.append(size)
            if x > 0 && x + size.width > maxWidth {
                x = 0
                y += rowHeight + 8
                rowHeight = 0
            }
            positions.append(CGPoint(x: x, y: y))
            x += size.width + 8
            totalWidth = max(totalWidth, x - 8)
            rowHeight = max(rowHeight, size.height)
        }
        return (CGSize(width: min(totalWidth, maxWidth), height: y + rowHeight), positions, sizes)
    }
}

#Preview {
    NavigationStack {
        PalaceDetailView(
            palace: PreviewData.sample.chart.palaces[0],
            chart: PreviewData.sample.chart
        )
    }
    .preferredColorScheme(.dark)
}
