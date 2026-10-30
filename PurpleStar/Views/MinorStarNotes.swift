import Foundation

/// Top10 辅星短文（20-28 词英文，voice 同主星百科：判决式）
enum MinorStarNotes {
    static let notes: [String: String] = [
        "文昌": "You write better than most and you know it. Your risk is polishing words instead of doing the work they describe.",
        "文曲": "Charm and taste come standard. You can talk your way into rooms and out of accountability. Make something. Stop narrating.",
        "左辅": "People step in to help you, often before you ask. Let them. Refusing support is not strength — it's slow vanity.",
        "右弼": "You attract quiet loyalty more than loud praise. The people who show up without being asked are your real network.",
        "天魁": "A senior person decides whether you climb this year. Earn it with results, not flattery. They can smell both from across the room.",
        "天钺": "Help arrives from an unexpected corner at your lowest moment. Don't be too proud to take it the first time.",
        "禄存": "Money sticks to you slowly, never in jackpots. You build real wealth by not being stupid, not by being clever.",
        "红鸾": "Romance finds you when you stop auditioning people. Drop the checklist. The person who fits will never match it anyway.",
        "天喜": "Good news lands on your calendar this year — a birth, a wedding, a win. Show up. Your absence gets remembered.",
        "擎羊": "Your edge cuts real people. Use it on problems, not friends. One sharp sentence is enough to end a ten-year friendship.",
    ]

    static func note(_ name: String) -> String? { notes[name] }
}
