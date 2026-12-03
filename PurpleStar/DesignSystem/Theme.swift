import SwiftUI

/// 圆角统一常量（禁止魔法数字；新代码一律引用）
enum Radius {
    static let s: CGFloat = 8
    static let m: CGFloat = 12
    static let l: CGFloat = 16
}

extension Color {
    init(hex: String) {
        var rgb: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&rgb)
        self.init(red: Double((rgb >> 16) & 0xFF) / 255,
                  green: Double((rgb >> 8) & 0xFF) / 255,
                  blue: Double(rgb & 0xFF) / 255)
    }
}

/// 「Imperial Night 帝王夜空」色板 + 字体规范
/// 西方现代质感（大留白/发丝线/玻璃拟态）× 中国符号（金/朱砂/玉/星紫）
enum Theme {

    // MARK: 背景
    static let bgTop = Color(hex: "14151B")
    static let bgBottom = Color(hex: "191A20")
    static let heroGradient = LinearGradient(colors: [bgTop, bgBottom], startPoint: .top, endPoint: .bottom)

    static let card = Color.white.opacity(0.06)
    static let cardSolid = Color(hex: "22232B")
    static let cardStroke = Color.white.opacity(0.12)

    // MARK: 主色
    static let gold = Color(hex: "D6B987")          // 金（主线）
    static let goldBright = Color(red: 0.96, green: 0.85, blue: 0.58)    // 亮金
    static let vermilion = Color(red: 0.86, green: 0.33, blue: 0.25)     // 朱砂
    static let jade = Color(red: 0.36, green: 0.72, blue: 0.62)          // 玉
    static let starPurple = Color(red: 0.62, green: 0.52, blue: 0.98)    // 星紫

    // MARK: 文字
    static let textPrimary = Color.white.opacity(0.94)
    static let textSecondary = Color(hex: "BFBEC6")
    static let textTertiary = Color(hex: "A7A6AE")

    // MARK: 渐变
    static let goldGradient = LinearGradient(
        colors: [gold, gold], startPoint: .topLeading, endPoint: .bottomTrailing
    )

    /// 四化配色：禄=玉、权=金橙、科=星紫、忌=朱砂
    static func sihuaColor(_ hua: String) -> Color {
        switch hua {
        case "禄": return jade
        case "权": return gold
        case "科": return starPurple
        case "忌": return vermilion
        default: return textSecondary
        }
    }

    // MARK: 旧名兼容（v0.1 视图引用，子任务适配后可删）
    static let background: Color = bgBottom
    static let cardBackground: Color = cardSolid
    static let purple: Color = starPurple
    static let accentText: Color = textPrimary
    static let secondaryText: Color = textSecondary
}

/// 字体规范：标题 serif（New York 气质），正文 SF，中文点缀 serif
enum AppFont {
    /// 大标题（serif，西方编辑感）
    static func display(_ size: CGFloat) -> Font {
        .system(size: size, weight: .semibold, design: .serif)
    }
    /// 小节标题（serif semibold）
    static func title(_ size: CGFloat) -> Font {
        .system(size: size, weight: .semibold, design: .serif)
    }
    /// 中文点缀（serif，提升 CJK 质感）
    static func cjk(_ size: CGFloat, weight: Font.Weight = .medium) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }
    /// 正文
    static func body(_ size: CGFloat = 15, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight)
    }
    /// 说明文字
    static func caption(_ size: CGFloat = 11, weight: Font.Weight = .medium) -> Font {
        .system(size: size, weight: weight)
    }
    /// 数字/干支（等宽）
    static func mono(_ size: CGFloat, weight: Font.Weight = .medium) -> Font {
        .system(size: size, weight: weight, design: .monospaced)
    }
}
