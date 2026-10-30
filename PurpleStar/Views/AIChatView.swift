import SwiftUI

/// 「Ask the Stars · AI 星语」
/// AI 对话功能的架构占位页。产品决策：功能上线前必须先展示隐私披露——
/// AI 对话是 PurpleStar 唯一会将数据（含出生信息）上传云端处理的部分。
/// 本页仅做 UI 占位与披露，不含任何实际 AI / 网络代码。
struct AIChatView: View {

    /// 隐私披露是否已接受（首次进入必须先看披露）
    @AppStorage("purplestar_ai_disclosure_accepted") private var disclosureAccepted = false
    /// 上线提醒候补名单
    @AppStorage("purplestar_ai_waitlist") private var waitlist = false

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            CosmicBackground()

            if disclosureAccepted {
                comingSoonState
            } else {
                disclosureState
            }
        }
        .navigationTitle("Ask the Stars · AI 星语")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - State A · 隐私披露（未接受）

    private var disclosureState: some View {
        ScrollView {
            GlassCard {
                VStack(spacing: 18) {
                    Image(systemName: "lock.shield")
                        .font(.system(size: 38, weight: .light))
                        .foregroundStyle(Theme.gold)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 8)

                    Text("Before you begin 开始之前")
                        .font(AppFont.title(20))
                        .foregroundStyle(Theme.textPrimary)
                        .multilineTextAlignment(.center)

                    GoldHairline()

                    Text("AI Chat sends your questions and your chart context to a cloud AI service for processing. Your birth data is included in these requests — this is the only part of PurpleStar that is not on-device. AI 对话会将你的问题与命盘信息上传至云端处理，出生信息包含在内。")
                        .font(AppFont.body(14))
                        .foregroundStyle(Theme.textSecondary)
                        .lineSpacing(5)
                        .fixedSize(horizontal: false, vertical: true)

                    Button {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            disclosureAccepted = true
                        }
                    } label: {
                        Text("I understand — Continue 我明白了")
                            .font(AppFont.body(15, weight: .semibold))
                            .foregroundStyle(Theme.bgTop)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 13)
                            .background(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(Theme.goldGradient)
                            )
                    }
                    .padding(.top, 4)

                    Button("Not now 暂不") {
                        dismiss()
                    }
                    .font(AppFont.body(14))
                    .foregroundStyle(Theme.textTertiary)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 32)
        }
    }

    // MARK: - State B · 已接受（功能即将上线）

    private var comingSoonState: some View {
        VStack(spacing: 22) {
            Spacer(minLength: 48)

            Image(systemName: "sparkles")
                .font(.system(size: 44, weight: .light))
                .foregroundStyle(Theme.goldBright)

            VStack(spacing: 8) {
                Text("AI Chat is coming soon 即将上线")
                    .font(AppFont.display(24))
                    .foregroundStyle(Theme.textPrimary)
                    .multilineTextAlignment(.center)

                Text("Your personal astrologer, always on call. 你的随身星象顾问。")
                    .font(AppFont.body(14))
                    .foregroundStyle(Theme.textSecondary)
                    .multilineTextAlignment(.center)
            }

            GoldHairline()
                .padding(.horizontal, 48)

            GlassCard {
                VStack(alignment: .leading, spacing: 8) {
                    Toggle(isOn: $waitlist) {
                        Text("Notify me when it launches 上线时提醒我")
                            .font(AppFont.body(14))
                            .foregroundStyle(Theme.textPrimary)
                    }
                    .tint(Theme.gold)

                    if waitlist {
                        Text("You're on the list. 已加入提醒名单。")
                            .font(AppFont.caption(11))
                            .foregroundStyle(Theme.jade)
                            .transition(.opacity)
                    }
                }
            }
            .padding(.horizontal, 20)

            Spacer()
        }
        .animation(.easeInOut(duration: 0.2), value: waitlist)
    }
}

#Preview {
    NavigationStack {
        AIChatView()
    }
}
