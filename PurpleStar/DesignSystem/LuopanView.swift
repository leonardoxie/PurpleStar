import SwiftUI

/// 罗盘（Luopan）—— 本 App 的签名东方组件。
///
/// 结构：外环二十八宿刻度（慢速自转）→ 十二地支环（子上南下? 子上 = 北位）
/// → 八卦环 → 中心太极。金色发丝线绘制，指针可指向命宫地支。
/// 用于：首页 hero、命盘中宫、加载态。尺寸自适应。
struct LuopanView: View {
    var size: CGFloat = 280
    /// 指针指向的地支索引（0=子…11=亥），nil = 不显示指针
    var highlightBranch: Int? = nil
    var animated: Bool = true
    /// 是否显示八卦环（小尺寸可关）
    var showsTrigrams: Bool = true

    @State private var spin = false

    private let trigrams = ["坎", "艮", "震", "巽", "离", "坤", "兑", "乾"] // 后天八卦位

    var body: some View {
        ZStack {
            // 底盘辉光
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Theme.starPurple.opacity(0.22), Theme.bgBottom.opacity(0.0)],
                        center: .center, startRadius: 0, endRadius: size * 0.55
                    )
                )

            ringCircles
            mansionTicks
            branchMarkers
            if showsTrigrams { trigramMarkers() }
            if let branch = highlightBranch { needle(branch) }
            taiji
        }
        .frame(width: size, height: size)
        .onAppear {
            guard animated, !spin else { return }
            withAnimation(.linear(duration: 120).repeatForever(autoreverses: false)) {
                spin = true
            }
        }
    }

    // MARK: - 同心圆环

    private var ringCircles: some View {
        ZStack {
            circleBorder(size * 0.98, lineWidth: 1.4, opacity: 0.55)
            circleBorder(size * 0.885, lineWidth: 0.6, opacity: 0.35)
            circleBorder(size * 0.66, lineWidth: 0.8, opacity: 0.35)
            if showsTrigrams { circleBorder(size * 0.44, lineWidth: 0.6, opacity: 0.3) }
            circleBorder(size * 0.34, lineWidth: 1.0, opacity: 0.45)
        }
    }

    private func circleBorder(_ d: CGFloat, lineWidth: CGFloat, opacity: Double) -> some View {
        Circle()
            .stroke(Theme.gold.opacity(opacity), lineWidth: lineWidth)
            .frame(width: d, height: d)
    }

    // MARK: - 二十八宿刻度（慢速自转的装饰环）

    private var mansionTicks: some View {
        ZStack {
            ForEach(0..<28, id: \.self) { i in
                let angle = Double(i) / 28 * 360 - 90
                Rectangle()
                    .fill(Theme.gold.opacity(i % 7 == 0 ? 0.55 : 0.28))
                    .frame(width: i % 7 == 0 ? 1.4 : 0.8, height: i % 7 == 0 ? 12 : 7)
                    .offset(x: radiusOffset(size * 0.822, angle).x,
                            y: radiusOffset(size * 0.822, angle).y)
            }
        }
        .rotationEffect(.degrees(spin ? 360 : 0))
    }

    // MARK: - 十二地支环（子在上 = 北）

    private var branchMarkers: some View {
        ZStack {
            ForEach(0..<12, id: \.self) { i in
                let angle = Double(i) * 30 - 90
                VStack(spacing: 1) {
                    Text(Glossary.branch(i))
                        .font(AppFont.cjk(size * 0.072, weight: .semibold))
                        .foregroundColor(Theme.goldBright.opacity(0.9))
                    Text(Glossary.branchEN[Glossary.branch(i)]?.components(separatedBy: " ").first ?? "")
                        .font(AppFont.caption(size * 0.026, weight: .medium))
                        .foregroundColor(Theme.textTertiary)
                }
                .offset(x: radiusOffset(size * 0.775, angle).x,
                        y: radiusOffset(size * 0.775, angle).y)
            }
        }
    }

    // MARK: - 八卦环

    private func trigramMarkers() -> some View {
        ZStack {
            ForEach(0..<8, id: \.self) { i in
                let angle = Double(i) / 8 * 360 - 90 + 22.5
                Text(trigrams[i])
                    .font(AppFont.cjk(size * 0.052))
                    .foregroundColor(Theme.gold.opacity(0.65))
                    .offset(x: radiusOffset(size * 0.55, angle).x,
                            y: radiusOffset(size * 0.55, angle).y)
            }
        }
    }

    // MARK: - 指针（指向命宫）

    private func needle(_ branch: Int) -> some View {
        ZStack {
            // 针身
            Capsule()
                .fill(
                    LinearGradient(colors: [Theme.vermilion, Theme.goldBright],
                                   startPoint: .center, endPoint: .top)
                )
                .frame(width: size * 0.014, height: size * 0.30)
                .offset(y: -size * 0.15)
            // 针尖
            Triangle()
                .fill(Theme.vermilion)
                .frame(width: size * 0.045, height: size * 0.06)
                .offset(y: -size * 0.33)
        }
        .rotationEffect(.degrees(Double(branch) * 30))
        .shadow(color: Theme.vermilion.opacity(0.5), radius: 5)
    }

    // MARK: - 中心太极

    private var taiji: some View {
        TaijiView(diameter: size * 0.30)
    }

    // MARK: - Helpers

    /// 极坐标 → 直角偏移（angle 以度计，-90 = 正上）
    private func radiusOffset(_ radius: CGFloat, _ angleDeg: Double) -> (x: CGFloat, y: CGFloat) {
        let rad = angleDeg * .pi / 180
        return (x: radius / 2 * cos(rad), y: radius / 2 * sin(rad))
    }
}

/// 太极（阴阳鱼）：亮金阳面 + 深色阴面 + 双鱼眼
struct TaijiView: View {
    var diameter: CGFloat
    /// 缓慢自转
    var spinning: Bool = false

    @State private var rotation = 0.0

    private var light: Color { Theme.goldBright.opacity(0.92) }
    private var dark: Color { Theme.bgTop.opacity(0.95) }

    var body: some View {
        ZStack {
            Circle().fill(light)
            Circle()
                .trim(from: 0.0, to: 0.5)
                .fill(dark)
            Circle()
                .fill(dark)
                .frame(width: diameter * 0.5, height: diameter * 0.5)
                .offset(y: -diameter * 0.25)
            Circle()
                .fill(light)
                .frame(width: diameter * 0.5, height: diameter * 0.5)
                .offset(y: diameter * 0.25)
            Circle()
                .fill(light)
                .frame(width: diameter * 0.11, height: diameter * 0.11)
                .offset(y: -diameter * 0.25)
            Circle()
                .fill(dark)
                .frame(width: diameter * 0.11, height: diameter * 0.11)
                .offset(y: diameter * 0.25)
            Circle()
                .stroke(Theme.gold.opacity(0.7), lineWidth: diameter * 0.02)
        }
        .frame(width: diameter, height: diameter)
        .rotationEffect(.degrees(rotation))
        .onAppear {
            guard spinning else { return }
            withAnimation(.linear(duration: 30).repeatForever(autoreverses: false)) {
                rotation = 360
            }
        }
    }
}

/// 针尖三角
struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.midX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        p.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

#Preview {
    ZStack {
        CosmicBackground()
        LuopanView(size: 320, highlightBranch: 5)
    }
    .preferredColorScheme(.dark)
}
