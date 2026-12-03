import SwiftUI

/// 星盘对比（合盘）：四维评分 + 判词 + 可分享判词海报。
/// 裂变逻辑：判词卡带品牌水印外传，被对比的人必须装 App 才能看全盘。
struct CompareView: View {
    let aName: String
    let aInput: BirthInput
    let bName: String
    let bInput: BirthInput

    @State private var result: CompareResult?
    @State private var errorMessage: String?

    var body: some View {
        ZStack {
            CosmicBackground()

            ScrollView {
                VStack(spacing: 16) {
                    if let result {
                        headlineCard(result)
                        dimensionsCard(result)
                        if let highlights = result.highlights, !highlights.isEmpty {
                            verdictCard("Cosmic Chemistry", "天作之合", highlights, color: Theme.jade)
                        }
                        if let warnings = result.warnings, !warnings.isEmpty {
                            verdictCard("Growth Edges", "磨合课题", warnings, color: Theme.vermilion)
                        }
                        if let notes = result.spouseNotes, !notes.isEmpty {
                            spouseNotesCard(notes)
                        }
                        if let score = result.score {
                            PosterButton(poster: SharePoster(edition: "Chart comparison", headline: "\(score) / 100",
                                bodyText: result.highlights?.first ?? "", branches: 6))
                        }
                    } else if let errorMessage {
                        GlassCard(padding: 16) {
                            Text(errorMessage)
                                .font(AppFont.body(12))
                                .foregroundColor(Theme.textSecondary)
                        }
                    } else {
                        ProgressView("Aligning two charts…")
                            .tint(Theme.gold)
                            .padding(.top, 80)
                    }
                    Spacer(minLength: 30)
                }
                .padding(16)
            }
        }
        .navigationTitle("Synastry 合盘")
        .navigationBarTitleDisplayMode(.inline)
        .task { load() }
    }

    // MARK: - 加载

    private func load() {
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                let chartA = try ZiweiEngine.shared.generate(aInput)
                let chartB = try ZiweiEngine.shared.generate(bInput)
                guard let birthA = chartA.chart.birthInfo, let birthB = chartB.chart.birthInfo else {
                    DispatchQueue.main.async { self.errorMessage = "Chart data missing." }
                    return
                }
                let r = try ZiweiEngine.shared.compareCharts(a: birthA, b: birthB)
                DispatchQueue.main.async {
                    self.result = r
                }
            } catch {
                DispatchQueue.main.async { self.errorMessage = error.localizedDescription }
            }
        }
    }

    // MARK: - 头部比分卡

    private func headlineCard(_ r: CompareResult) -> some View {
        GlassCard(padding: 18) {
            VStack(spacing: 12) {
                HStack {
                    personColumn(aName, r.aInfo)
                    Spacer()
                    bigScore(r.score ?? 0)
                    Spacer()
                    personColumn(bName, r.bInfo)
                }
                GoldHairline()
                HStack(spacing: 10) {
                    relationBadge(r.relBranch, r.elemRel)
                }
            }
        }
    }

    private func personColumn(_ name: String, _ info: TwinChartInfo?) -> some View {
        VStack(spacing: 4) {
            Text(name)
                .font(AppFont.title(15))
                .foregroundColor(Theme.textPrimary)
                .lineLimit(1)
            ForEach(info?.mingGongMajorStars ?? [], id: \.self) { star in
                Text("\(star) · \(Glossary.starEN[star] ?? "")")
                    .font(AppFont.caption(9))
                    .foregroundColor(Theme.gold.opacity(0.9))
            }
            if let ju = info?.wuxingJuName {
                Text(ju)
                    .font(AppFont.cjk(8))
                    .foregroundColor(Theme.textTertiary)
            }
        }
        .frame(maxWidth: 110)
    }

    private func bigScore(_ score: Int) -> some View {
        VStack(spacing: 2) {
            Text("\(score)")
                .font(AppFont.display(46))
                .foregroundColor(Theme.goldBright)
            Text("MATCH")
                .font(AppFont.caption(9, weight: .bold))
                .tracking(2)
                .foregroundColor(Theme.textTertiary)
        }
    }

    private func relationBadge(_ rel: String?, _ elem: String?) -> some View {
        HStack(spacing: 8) {
            if let rel {
                ChipBadge(text: relText(rel), highlighted: rel != "clash",
                          color: rel == "clash" ? Theme.vermilion : Theme.jade)
            }
            if let elem {
                ChipBadge(text: elemText(elem), highlighted: elem == "sheng",
                          color: elem == "ke" ? Theme.vermilion : Theme.gold)
            }
        }
    }

    private func relText(_ rel: String) -> String {
        switch rel {
        case "liuhe": return "六合 Six Harmony"
        case "sanhe": return "三合 Trinity"
        case "same": return "同支 Same Branch"
        case "clash": return "相冲 Opposition"
        default: return "Neutral 平"
        }
    }

    private func elemText(_ elem: String) -> String {
        switch elem {
        case "sheng": return "相生 Growing"
        case "ke": return "相克 Friction"
        case "same": return "同元 Same Element"
        default: return "Neutral 平"
        }
    }

    // MARK: - 四维

    private func dimensionsCard(_ r: CompareResult) -> some View {
        GlassCard(padding: 16) {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader(english: "Four Dimensions", chinese: "四维合盘")
                if let d = r.dimensions {
                    dimensionBar("Identity 共鸣", d.identity, Theme.gold)
                    dimensionBar("Communication 沟通", d.communication, Theme.starPurple)
                    dimensionBar("Partnership 亲密", d.partnership, Theme.vermilion)
                    dimensionBar("Support 相生", d.support, Theme.jade)
                }
            }
        }
    }

    private func dimensionBar(_ label: String, _ value: Int, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(label)
                    .font(AppFont.caption(11))
                    .foregroundColor(Theme.textSecondary)
                Spacer()
                Text("\(value)")
                    .font(AppFont.mono(11, weight: .bold))
                    .foregroundColor(color)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.08))
                    Capsule()
                        .fill(color.opacity(0.85))
                        .frame(width: geo.size.width * CGFloat(max(0, min(100, value))) / 100)
                }
            }
            .frame(height: 6)
        }
    }

    // MARK: - 判词

    private func verdictCard(_ en: String, _ zh: String, _ lines: [String], color: Color) -> some View {
        GlassCard(padding: 16) {
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(english: en, chinese: zh)
                ForEach(lines, id: \.self) { line in
                    HStack(alignment: .top, spacing: 8) {
                        Text("✦")
                            .font(.system(size: 8))
                            .foregroundColor(color)
                            .padding(.top, 3)
                        Text(line)
                            .font(AppFont.body(12))
                            .foregroundColor(Theme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
    }

    private func spouseNotesCard(_ notes: [SpouseNote]) -> some View {
        GlassCard(padding: 16) {
            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(english: "Partnership Palaces", chinese: "夫妻宫参考")
                ForEach(Array(notes.prefix(4).enumerated()), id: \.offset) { _, note in
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(note.person == "a" ? aName : bName) · \(note.star) \(Glossary.starEN[note.star] ?? "")")
                            .font(AppFont.caption(11, weight: .semibold))
                            .foregroundColor(Theme.gold)
                        Text(note.summaryZh)
                            .font(AppFont.cjk(11))
                            .foregroundColor(Theme.textSecondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Text("出自《紫微斗数全书》夫妻宫体系，仅作文化参考。")
                    .font(AppFont.caption(8))
                    .foregroundColor(Theme.textTertiary)
            }
        }
    }
}
