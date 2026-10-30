import SwiftUI

/// 问事 · Ask the Oracle —— 掷一签，得一句箴言。
/// 确定性签文：同一问题同一天同签。定位为反思指引（非事实预言）。
struct AskOracleView: View {
    @State private var question = ""
    @State private var answer: OracleAnswer?
    @State private var isDrawing = false
    @StateObject private var shake = ShakeDetector()

    struct OracleAnswer: Identifiable {
        let id = UUID()
        let sign: String      // 签号，如 "上上签 · 17"
        let line: String      // 签诗/箴言
        let guidance: String  // 解签
    }

    /// 签文池（确定性选取）
    private static let signs: [(String, String, String)] = [
        ("上上签", "The tide you have been waiting for is already turning.", "What feels like delay is preparation. Keep the watch; the window opens wider than you expect."),
        ("上吉签", "A small door, opened willingly, leads to a larger room.", "Accept the modest invitation. Scale arrives later — first comes the doorway."),
        ("中吉签", "What you water grows; what you stare at does not.", "Return your attention to one controllable act today. Effort compounds quietly."),
        ("上上签", "The answer is older than the question — it lives in your first instinct.", "You already know. The analysis is a delay tactic dressed as diligence."),
        ("中平签", "Still waters are not idle — they are gathering.", "A slow day is not a wasted day. Rest is part of the method."),
        ("中吉签", "The rope you push will not move; the one you pull follows.", "Stop persuading. Move first, and let people follow the motion."),
        ("下下签", "Not every storm is yours to sail into.", "Step back from the fight that was never your war. Preservation is strategy."),
        ("上吉签", "The teacher appears when the student stops shopping for teachers.", "Commit to the craft in front of you. Depth beats new beginnings this season."),
        ("中平签", "A bridge half-built still points the way across.", "Finish the smallest remaining piece. Momentum returns with completion."),
        ("上上签", "Fortune favors the one who is already walking.", "Decide before you feel ready — readiness is a story told afterwards."),
        ("中吉签", "What you release with grace returns as space.", "Let one obligation go today without guilt. Space is an asset."),
        ("下下签", "The loud choice is rarely the wise one this week.", "Choose the quieter option. Noise is not momentum."),
        ("中平签", "The seed does not negotiate with the soil — it simply stays.", "Stay with the uncomfortable middle. Roots are built in the dark."),
        ("上吉签", "A name spoken kindly lands like a coin in a jar.", "Reach out to the person you thought of twice today."),
        ("上上签", "The map is finished; only the walking remains.", "Stop redrawing the plan. The next step is visible from where you stand."),
        ("中吉签", "Water finds the low ground and fills it — be the water.", "Aim for the neglected corner of the problem. It is where value hides."),
        ("中平签", "The second arrow is the one you fire at yourself.", "Let the mistake be the mistake — not a verdict on who you are."),
        ("下下签", "Do not sign the contract the room is rushing you to sign.", "Delay one day. Pressure is information about them, not about the deal."),
        ("上吉签", "What is done with love is never small.", "Treat today's ordinary task as an offering. Scale is not the measure."),
        ("中平签", "The wind changed while you were reviewing the old forecast.", "Update your assumptions. Yesterday's data is suspect."),
        ("上上签", "Two stones, placed steadily, outbuild a tower of one.", "Choose consistency over intensity. Return again tomorrow."),
        ("中吉签", "The question behind your question deserves the answer.", "Ask yourself what you were really asking. Then answer that."),
        ("下下签", "Guard the gate before you march the army.", "Secure the basics — sleep, funds, boundaries — before the expansion."),
        ("上吉签", "The season turns on the smallest hinge.", "One honest sentence unlocks the stalemate. Say it."),
    ]

    var body: some View {
        ZStack {
            CosmicBackground()

            ScrollView {
                VStack(spacing: 18) {
                    header

                    GlassCard(padding: 16) {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("Your question 你的问题")
                                .font(AppFont.caption(11, weight: .semibold))
                                .foregroundStyle(Theme.textSecondary)
                            TextField("Ask anything… 问一事", text: $question, axis: .vertical)
                                .lineLimit(2...4)
                                .textFieldStyle(.plain)
                                .frame(maxWidth: .infinity)
                                .contentShape(Rectangle())
                                .foregroundStyle(Theme.textPrimary)
                                .padding(10)
                                .background(Theme.bgTop.opacity(0.5))
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                            Button(action: draw) {
                                HStack {
                                    if isDrawing { ProgressView().tint(Theme.bgTop) }
                                    Text("Draw a Sign 求签")
                                        .font(AppFont.title(15))
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(Theme.goldGradient)
                                .foregroundStyle(Theme.bgTop)
                                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                            }
                            .disabled(question.trimmingCharacters(in: .whitespaces).isEmpty || isDrawing)
                        }
                    }

                    if let answer {
                        signCard(answer)
                    }

                    Spacer(minLength: 30)
                }
                .padding(16)
            }
        }
        .navigationTitle("Ask the Oracle 问事")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            shake.onShake = { draw() }
            shake.start()
        }
        .onDisappear { shake.stop() }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("One question. One sign.")
                .font(AppFont.display(22))
                .foregroundStyle(Theme.goldBright)
            Text("心诚则灵 · The oracle answers in reflection, not prophecy.")
                .font(AppFont.cjk(11))
                .foregroundStyle(Theme.gold.opacity(0.8))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func signCard(_ answer: OracleAnswer) -> some View {
        GlassCard(padding: 20) {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    SealStamp(text: "签", size: 34, rotation: -6)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(answer.sign)
                            .font(AppFont.title(16))
                            .foregroundStyle(Theme.goldBright)
                        Text("Your sign 你的签")
                            .font(AppFont.caption(9))
                            .foregroundStyle(Theme.textTertiary)
                    }
                    Spacer()
                }

                GoldHairline()

                Text(answer.line)
                    .font(AppFont.display(19))
                    .foregroundStyle(Theme.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)

                Text(answer.guidance)
                    .font(AppFont.body(13))
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func draw() {
        isDrawing = true
        DispatchQueue.global(qos: .userInitiated).async {
            // 确定性：问题 + 当日 → 同签
            let text = question.lowercased()
            var hash: UInt64 = 1469598103934665603
            for ch in text.unicodeScalars {
                hash ^= UInt64(ch.value)
                hash = hash &* 1099511628211
            }
            let day = Calendar.current.dateComponents([.year, .month, .day], from: Date())
            for v in [day.year ?? 0, day.month ?? 0, day.day ?? 0] {
                hash ^= UInt64(v)
                hash = hash &* 1099511628211
            }
            let idx = Int(hash % UInt64(Self.signs.count))
            let picked = Self.signs[idx]
            let result = OracleAnswer(sign: "\(picked.0) · \(idx + 1)", line: picked.1, guidance: picked.2)
            DispatchQueue.main.async {
                Haptics.impact(.heavy)
                withAnimation(.easeOut(duration: 0.4)) {
                    self.answer = result
                    self.isDrawing = false
                }
            }
        }
    }
}

#Preview {
    NavigationStack { AskOracleView() }
        .preferredColorScheme(.dark)
}
