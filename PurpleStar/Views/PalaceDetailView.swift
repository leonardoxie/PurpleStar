import SwiftUI

/// 单宫详情 —— 「Imperial Night」编辑杂志式排版。
/// 英文叙事为主，中文（宫名/干支/四化）作文化点缀。
struct PalaceDetailView: View {
    let palace: Palace
    let chart: ZiweiChart

    private var palaceTitleEN: String {
        Glossary.palaceEN[palace.name] ?? palace.name
    }

    var body: some View {
        ZStack {
            CosmicBackground()

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    header
                    palaceReadingSection
                    if palace.isEmpty == true { borrowedSection }
                    starSection("Major Stars", palace.majorStars)
                    starSection("Supporting Stars", palace.minorStars)
                    starSection("Challenging Stars", palace.shaStars)
                    if let selfSihua = palace.selfSihua, !selfSihua.isEmpty {
                        selfSihuaSection(selfSihua)
                    }
                    if chart.daXians.contains(where: { $0.palaceBranch == palace.branch }) {
                        daxianSection
                    }
                    Spacer(minLength: 36)
                }
                .padding(.horizontal, 18)
                .padding(.top, 12)
            }
        }
        .navigationTitle(palaceTitleEN)
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Header（杂志开篇卡）

    private var header: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(palaceTitleEN)
                            .font(AppFont.display(28))
                            .foregroundColor(Theme.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                            .accessibilityAddTraits(.isHeader)

                        if palaceTitleEN != palace.name {
                            Text(palace.name)
                                .font(AppFont.cjk(13, weight: .medium))
                                .foregroundColor(Theme.gold.opacity(0.85))
                        }
                    }

                    Spacer(minLength: 12)

                    // 命宫 / 身宫 印章
                    if palace.isMingGong == true {
                        SealStamp(text: "命", size: 34)
                            .accessibilityHidden(true)
                    }
                    if palace.isShenGong == true {
                        SealStamp(text: "身", size: 34, rotation: 4)
                            .accessibilityHidden(true)
                    }
                }

                // 干支 / 对宫 / 大限年龄 —— 胶囊徽章一排
                FlowChipsView(chips: headerChips)
            }
        }
    }

    private var headerChips: [(String, Bool)] {
        var chips: [(String, Bool)] = []
        let stem = Glossary.stem(palace.stem)
        let branch = Glossary.branch(palace.branch)
        chips.append(("\(Glossary.stemEN[stem] ?? stem) · \(Glossary.branchEN[branch] ?? branch)", false))
        if palace.isShenGong == true { chips.append((String(localized: "Body Palace"), true)) }
        if let opposite = palace.oppositeBranch, let other = chart.palace(atBranch: opposite) {
            let name = Glossary.palaceEN[other.name] ?? other.name
            chips.append((String(localized: "Opposite: \(name)"), false))
        }
        if let ages = palace.daXianAge, ages.count == 2 {
            chips.append((String(localized: "Ages \(ages[0])–\(ages[1])"), false))
        }
        return chips
    }

    // MARK: - 空宫 / 借星

    private var borrowedSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                sectionTitle("Borrowed Stars")
                let source = palace.borrowedFromName.map { Glossary.palaceEN[$0] ?? $0 }
                if let source {
                    detailText("This palace has no major stars of its own. In the traditional reading, use the major stars from \(source) here, but give them less weight.")
                } else {
                    detailText("This palace has no major stars of its own. In the traditional reading, use the major stars from the opposite palace here, but give them less weight.")
                }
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

    private func starSection(_ title: LocalizedStringKey, _ stars: [Star]) -> some View {
        Group {
            if !stars.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    sectionTitle(title)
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
                    sectionTitle("What this palace represents")
                    detailText("These are traditional interpretations for reflection, not predictions.")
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
            HStack(alignment: .top, spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(Glossary.star(star.name))
                        .font(AppFont.title(16))
                        .foregroundColor(Theme.textPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                    if Glossary.starEN[star.name] != nil {
                        Text(star.name)
                            .font(AppFont.cjk(11))
                            .foregroundStyle(Theme.textSecondary)
                    }
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(Theme.textTertiary)
                    .accessibilityHidden(true)
            }
            if let raw = star.brightnessRaw, !raw.isEmpty {
                Text("Star strength: \(Glossary.brightnessEN[raw] ?? raw)")
                    .font(AppFont.caption(11))
                    .foregroundStyle(Theme.textSecondary)
            }
            if let hua = star.siHuaMark {
                Text("Transformation: \(Glossary.sihuaEN[hua] ?? hua)")
                    .font(AppFont.caption(11))
                    .foregroundStyle(Theme.sihuaColor(hua))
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
        .contentShape(Rectangle())
    }

    // MARK: - 宫干自化

    private func selfSihuaSection(_ marks: [SelfSihuaMark]) -> some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                sectionTitle("Self-Transformations")

                detailText("A palace’s stem is a traditional calendar marker. A self-transformation occurs when that marker assigns a transformation to a star in the same palace.")

                GoldHairline().frame(width: 120)

                ForEach(Array(marks.enumerated()), id: \.offset) { _, mark in
                    transformationRow(mark.siHua, mark.starName)
                }
            }
        }
    }

    // MARK: - 大限

    private var daxianSection: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 10) {
                sectionTitle("Decade Cycles")

                detailText("This palace is the focus for the ten-year span below. The chart uses traditional age reckoning, which starts at one.")

                ForEach(Array(chart.daXians.enumerated()), id: \.offset) { index, dx in
                    if dx.palaceBranch == palace.branch {
                        daxianRow(index: index, dx: dx)
                    }
                }
            }
        }
    }

    private func daxianRow(index: Int, dx: DaXian) -> some View {
        let isCurrent = index == chart.currentDaXianIndex
        return VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Text("Ages \(dx.startAge)–\(dx.endAge)")
                    .font(AppFont.mono(15, weight: .semibold))
                    .foregroundColor(isCurrent ? Theme.goldBright : Theme.textPrimary)
                if isCurrent {
                    Text("Current cycle")
                        .font(AppFont.caption(11, weight: .semibold))
                        .foregroundStyle(Theme.gold)
                }
                Spacer()
            }

            if let sihua = dx.siHua {
                VStack(alignment: .leading, spacing: 8) {
                    transformationRow("禄", sihua.lu)
                    transformationRow("权", sihua.quan)
                    transformationRow("科", sihua.ke)
                    transformationRow("忌", sihua.ji)
                }
            }
        }
        .padding(.vertical, 4)
    }

    private func transformationRow(_ hua: String, _ star: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(Glossary.sihuaEN[hua] ?? hua)
                .font(AppFont.caption(11, weight: .semibold))
                .foregroundColor(Theme.sihuaColor(hua))
            Text(Glossary.star(star))
                .font(AppFont.body(13))
                .foregroundColor(Theme.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }

    private func sectionTitle(_ title: LocalizedStringKey) -> some View {
        Text(title)
            .font(AppFont.title(16))
            .foregroundStyle(Theme.textPrimary)
            .accessibilityAddTraits(.isHeader)
    }

    private func detailText(_ text: LocalizedStringKey) -> some View {
        Text(text)
            .font(AppFont.body(13))
            .foregroundStyle(Theme.textSecondary)
            .fixedSize(horizontal: false, vertical: true)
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

#if DEBUG
#Preview {
    NavigationStack {
        PalaceDetailView(
            palace: PreviewData.sample.chart.palaces[0],
            chart: PreviewData.sample.chart
        )
    }
    .preferredColorScheme(.dark)
}
#endif
