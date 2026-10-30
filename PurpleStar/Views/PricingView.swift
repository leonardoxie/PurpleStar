import SwiftUI

/// 价格页 Pricing：限时免费 Launch Offer 标注
/// 原生 List（深空背景 + 隐藏滚动底色），安静的金色点缀
struct PricingView: View {

    private struct Plan: Identifiable {
        let id = UUID()
        let title: String
        let subtitle: String
        let originalPrice: String
    }

    private let plans: [Plan] = [
        Plan(title: "Full Reading 全盘解读",
             subtitle: "Complete natal chart interpretation",
             originalPrice: "$3.99"),
        Plan(title: "Annual Fortune Report 年度大运",
             subtitle: "Your year ahead, month by month",
             originalPrice: "$5.99"),
        Plan(title: "Premium Monthly 订阅",
             subtitle: "coming soon 即将推出",
             originalPrice: "$7.99/mo"),
    ]

    var body: some View {
        List {

            // 顶部横幅：限时免费
            Section {
                GlassCard {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 8) {
                            Image(systemName: "gift.fill")
                                .foregroundStyle(Theme.gold)
                            Text("Free during our launch period")
                                .font(AppFont.title(17))
                                .foregroundStyle(Theme.textPrimary)
                        }
                        Text("until December 31, 2026")
                            .font(AppFont.body(14))
                            .foregroundStyle(Theme.textSecondary)
                        Text("「限时免费」")
                            .font(AppFont.cjk(11))
                            .foregroundStyle(Theme.gold.opacity(0.8))
                    }
                }
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets(top: 6, leading: 4, bottom: 6, trailing: 4))
            }

            // 三档方案：原价划线 + Free now 徽章
            Section("Plans 价格方案") {
                ForEach(plans) { plan in
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(plan.title)
                                .font(AppFont.body(15, weight: .medium))
                                .foregroundStyle(Theme.textPrimary)
                            Text(plan.subtitle)
                                .font(AppFont.caption(11))
                                .foregroundStyle(Theme.textSecondary)
                        }
                        Spacer(minLength: 8)
                        VStack(alignment: .trailing, spacing: 5) {
                            Text(plan.originalPrice)
                                .font(AppFont.caption(12))
                                .foregroundStyle(Theme.textTertiary)
                                .strikethrough(true, color: Theme.textTertiary)
                            ChipBadge(text: "Free now 免费中", highlighted: true)
                        }
                    }
                    .padding(.vertical, 2)
                }
            }

            // 页脚说明
            Section {
                Text("After the launch period, some content becomes paid and light ads may appear in the Discover feed — never in your charting flow. 限时后部分内容收费，轻量广告仅出现在发现页。")
                    .font(AppFont.caption(11))
                    .foregroundStyle(Theme.textTertiary)
                    .listRowBackground(Color.clear)
            }
        }
        .scrollContentBackground(.hidden)
        .background(CosmicBackground())
        .navigationTitle("Pricing 价格")
        .navigationBarTitleDisplayMode(.inline)
    }
}
