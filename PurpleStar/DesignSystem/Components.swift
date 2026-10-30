import SwiftUI

// MARK: - 宇宙背景（渐变 + 星点 + 云纹角饰）

/// 全屏背景：靛蓝紫渐变 + 固定星点 + 右上角祥云纹。所有主界面统一使用。
struct CosmicBackground: View {

    /// 固定种子星点（避免每次刷新跳动）
    private static let starPoints: [(x: CGFloat, y: CGFloat, r: CGFloat, o: Double)] = {
        var seed: UInt64 = 20261029
        func next() -> CGFloat {
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            return CGFloat((seed >> 33) % 1000) / 1000
        }
        return (0..<52).map { _ in
            (x: next(), y: next(), r: 0.6 + next() * 1.6, o: 0.15 + Double(next()) * 0.6)
        }
    }()

    var body: some View {
        ZStack {
            Theme.heroGradient.ignoresSafeArea()

            GeometryReader { geo in
                ForEach(Array(Self.starPoints.enumerated()), id: \.offset) { _, s in
                    Circle()
                        .fill(Theme.goldBright.opacity(s.o))
                        .frame(width: s.r * 2, height: s.r * 2)
                        .position(x: s.x * geo.size.width, y: s.y * geo.size.height)
                }
            }
            .allowsHitTesting(false)

            CloudMotif()
                .stroke(Theme.gold.opacity(0.12), lineWidth: 1.2)
                .frame(width: 170, height: 90)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                .padding(.top, 8)
                .allowsHitTesting(false)
        }
    }
}

/// 祥云纹（简化卷云轮廓，角饰用）
struct CloudMotif: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width, h = rect.height
        p.move(to: CGPoint(x: w, y: h * 0.15))
        p.addQuadCurve(to: CGPoint(x: w * 0.62, y: h * 0.28), control: CGPoint(x: w * 0.85, y: h * 0.02))
        p.addQuadCurve(to: CGPoint(x: w * 0.55, y: h * 0.55), control: CGPoint(x: w * 0.38, y: h * 0.32))
        p.addQuadCurve(to: CGPoint(x: w * 0.72, y: h * 0.72), control: CGPoint(x: w * 0.62, y: h * 0.78))
        p.addQuadCurve(to: CGPoint(x: w * 0.66, y: h * 0.88), control: CGPoint(x: w * 0.82, y: h * 0.86))
        p.addQuadCurve(to: CGPoint(x: w * 0.34, y: h * 0.80), control: CGPoint(x: w * 0.42, y: h * 1.02))
        p.addQuadCurve(to: CGPoint(x: w * 0.28, y: h * 0.52), control: CGPoint(x: w * 0.08, y: h * 0.72))
        p.addQuadCurve(to: CGPoint(x: w * 0.48, y: h * 0.18), control: CGPoint(x: w * 0.18, y: h * 0.22))
        p.addQuadCurve(to: CGPoint(x: w, y: h * 0.15), control: CGPoint(x: w * 0.70, y: h * -0.06))
        return p
    }
}

// MARK: - 玻璃卡片

/// 玻璃拟态卡片：半透明面 + 金色发丝描边 + 柔和投影
struct GlassCard<Content: View>: View {
    var cornerRadius: CGFloat = 16  // Radius.l
    var padding: CGFloat = 18
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.cardSolid.opacity(0.72))
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Theme.gold.opacity(0.12), lineWidth: 0.5)
            )
    }
}

// MARK: - 章节标题

/// 章节标题：英文大标题（serif）+ 中文小注（金色）
struct SectionHeader: View {
    let english: String
    var chinese: String? = nil
    var showHairline: Bool = true

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(english)
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(Theme.textSecondary)
                .kerning(0.8)
            if let chinese {
                Text(chinese)
                    .font(AppFont.cjk(10))
                    .foregroundColor(Theme.gold.opacity(0.65))
            }
        }
    }
}

/// 金色发丝线（左实右虚渐隐）
struct GoldHairline: View {
    var body: some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [Theme.gold.opacity(0.8), Theme.gold.opacity(0.0)],
                    startPoint: .leading, endPoint: .trailing
                )
            )
            .frame(height: 1)
    }
}

// MARK: - 印章

/// 朱砂印章（命宫/身宫标记、章节落款）
struct SealStamp: View {
    let text: String
    var size: CGFloat = 40
    var rotation: Double = -5

    var body: some View {
        Text(text)
            .font(AppFont.cjk(size * 0.48, weight: .bold))
            .foregroundColor(.white.opacity(0.95))
            .frame(width: size, height: size)
            .background(
                RoundedRectangle(cornerRadius: size * 0.14, style: .continuous)
                    .fill(Theme.vermilion.opacity(0.88))
            )
            .overlay(
                RoundedRectangle(cornerRadius: size * 0.14, style: .continuous)
                    .stroke(Color.white.opacity(0.25), lineWidth: 1)
            )
            .rotationEffect(.degrees(rotation))
            .shadow(color: Theme.vermilion.opacity(0.35), radius: 6, y: 3)
    }
}

// MARK: - 徽章

/// 通用胶囊徽章
struct ChipBadge: View {
    let text: String
    var highlighted: Bool = false
    var color: Color = Theme.gold

    var body: some View {
        Text(text)
            .font(AppFont.caption(11, weight: highlighted ? .bold : .medium))
            .padding(.horizontal, 9)
            .padding(.vertical, 4)
            .background(highlighted ? color.opacity(0.16) : Color.white.opacity(0.06))
            .foregroundColor(highlighted ? color : Theme.textSecondary)
            .clipShape(Capsule())
    }
}

/// 四化徽章（禄=玉/权=金/科=紫/忌=朱砂）
struct SiHuaBadge: View {
    let hua: String
    var compact: Bool = false

    var body: some View {
        Text(compact ? hua : "\(hua) \(Glossary.sihuaEN[hua] ?? "")")
            .font(AppFont.caption(compact ? 8 : 10, weight: .bold))
            .padding(.horizontal, compact ? 4 : 7)
            .padding(.vertical, compact ? 1 : 3)
            .background(Theme.sihuaColor(hua).opacity(0.13))
            .foregroundColor(Theme.sihuaColor(hua))
            .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
    }
}

/// 星辰亮度徽章
struct BrightnessBadge: View {
    let raw: String
    var compact: Bool = false

    var body: some View {
        Text(compact ? raw : Glossary.brightness(raw))
            .font(AppFont.caption(compact ? 7 : 10, weight: .medium))
            .padding(.horizontal, compact ? 3 : 6)
            .padding(.vertical, compact ? 1 : 2)
            .background(Color.white.opacity(0.08))
            .foregroundColor(brightnessColor)
            .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
    }

    private var brightnessColor: Color {
        switch raw {
        case "庙", "旺": return Theme.goldBright
        case "得", "利": return Theme.jade
        case "平": return Theme.textSecondary
        default: return Theme.textTertiary
        }
    }
}
