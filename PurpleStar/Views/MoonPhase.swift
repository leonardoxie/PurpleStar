import Foundation

/// 今日月相（纯计算，无需引擎）：朔望月算法 + 八相名 + 寓意短句
enum MoonPhase {

    struct Info {
        let name: String    // "Full Moon"
        let zh: String      // "满月"
        let symbol: String  // 🌕
        let meaning: String
    }

    static func today(_ date: Date = Date()) -> Info {
        let synodic = 29.530588853
        // 2000-01-06 18:14 UTC 已知新月
        let knownNewMoon: TimeInterval = 946_729_860
        let days = date.timeIntervalSince1970 - knownNewMoon
        var age = (days / 86400).truncatingRemainder(dividingBy: synodic)
        if age < 0 { age += synodic }
        let f = age / synodic   // 0 新月 → 0.5 满月 → 1 新月

        switch f {
        case ..<0.021, 0.979...:
            return Info(name: "New Moon", zh: "新月", symbol: "🌑",
                        meaning: "Plant seeds. Intentions set now grow with the cycle. 播种许愿。")
        case ..<0.229:
            return Info(name: "Waxing Crescent", zh: "娥眉月", symbol: "🌒",
                        meaning: "Nurture what you started — quiet growth, little visibility. 悄然生长。")
        case ..<0.271:
            return Info(name: "First Quarter", zh: "上弦月", symbol: "🌓",
                        meaning: "Decide and act. Friction now is feedback, not failure. 决断行动。")
        case ..<0.479:
            return Info(name: "Waxing Gibbous", zh: "盈凸月", symbol: "🌔",
                        meaning: "Refine and adjust. The finish line rewards patience. 打磨调整。")
        case ..<0.521:
            return Info(name: "Full Moon", zh: "满月", symbol: "🌕",
                        meaning: "Culmination and clarity. See what has come to light. 圆满显形。")
        case ..<0.729:
            return Info(name: "Waning Gibbous", zh: "亏凸月", symbol: "🌖",
                        meaning: "Share and teach. Gratitude multiplies what remains. 分享感恩。")
        case ..<0.771:
            return Info(name: "Last Quarter", zh: "下弦月", symbol: "🌗",
                        meaning: "Release and forgive. Clear the ground for the next cycle. 放下清场。")
        default:
            return Info(name: "Waning Crescent", zh: "残月", symbol: "🌘",
                        meaning: "Rest and reflect. Surrender before the new beginning. 休憩沉淀。")
        }
    }
}
