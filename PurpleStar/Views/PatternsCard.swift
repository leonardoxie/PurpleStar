import SwiftUI

/// 格局卡：命盘格局命名（patterns.ts 格局库）+ 命宫摘要
struct PatternsCard: View {
    let patterns: [ChartPattern]
    let mingSummary: MingGongSummary?

    var body: some View {
        GlassCard(padding: 16) {
            VStack(alignment: .leading, spacing: 12) {
                SectionHeader(english: "Destiny Patterns", chinese: "命盘格局")

                if let summary = mingSummary, !summary.nature.isEmpty {
                    HStack(spacing: 8) {
                        ChipBadge(text: summary.nature, highlighted: true, color: Theme.gold)
                        ForEach(summary.keywords, id: \.self) { kw in
                            Text(kw)
                                .font(AppFont.cjk(10))
                                .foregroundColor(Theme.textSecondary)
                        }
                    }
                }

                if patterns.isEmpty {
                    Text("No classical pattern detected — an open canvas.")
                        .font(AppFont.body(12))
                        .foregroundColor(Theme.textSecondary)
                } else {
                    ForEach(Array(patterns.prefix(4).enumerated()), id: \.offset) { _, pattern in
                        VStack(alignment: .leading, spacing: 3) {
                            HStack(spacing: 8) {
                                Text(pattern.name)
                                    .font(AppFont.cjk(13, weight: .semibold))
                                    .foregroundColor(levelColor(pattern.level))
                                if let source = pattern.source, !source.isEmpty {
                                    Text(source)
                                        .font(AppFont.caption(8))
                                        .foregroundColor(Theme.textTertiary)
                                        .lineLimit(1)
                                }
                            }
                            Text(pattern.description)
                                .font(AppFont.body(11))
                                .foregroundColor(Theme.textSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        if pattern.name != patterns.prefix(4).last?.name {
                            GoldHairline().opacity(0.35)
                        }
                    }
                }
            }
        }
    }

    private func levelColor(_ level: String) -> Color {
        switch level {
        case "excellent": return Theme.goldBright
        case "good": return Theme.jade
        case "caution": return Theme.vermilion
        default: return Theme.textPrimary
        }
    }
}