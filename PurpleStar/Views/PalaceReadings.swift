import Foundation

/// 十二宫位诠释 —— 英文解读内容层。
struct PalaceReading {
    let name: String      // "命宫"
    let nameEn: String    // "Life Palace"
    let domain: String    // 50-80 词：管什么
    let howToRead: String // 30-50 词：怎么读这里的星
    let question: String  // 一句反思问题
}

enum PalaceReadings {

    static let all: [PalaceReading] = [ming, xiongdi, fuqi, zinü, caibo, jie, qianyi, jiaoyou,
                                       guanlu, tianzai, fude, fumu]

    static func reading(_ name: String) -> PalaceReading? {
        all.first { $0.name == name }
    }

    static let ming = PalaceReading(
        name: "命宫", nameEn: "Life Palace",
        domain: "The throne room of the chart — who you are when no one is assigning you a role. Your temperament, your instinctive way of meeting the world, the face you wear before strategy begins. Everything else in the chart is read relative to this palace; it is the sentence from which every other sentence takes its meaning.",
        howToRead: "The major stars here describe your core nature; their brightness shows how freely that nature expresses. No major stars? The borrowed stars from the opposite palace still speak — through you, but in a quieter voice.",
        question: "When no one is watching and nothing is required of me, who am I actually?"
    )

    static let xiongdi = PalaceReading(
        name: "兄弟", nameEn: "Siblings Palace",
        domain: "The cast of your equals — siblings, oldest friends, partners in ventures. This palace shows how you share space with people who started at the same line as you: whether collaboration is easy weather or a slow negotiation, and whether your circle gives or drains.",
        howToRead: "Generous stars here promise loyal allies; sparse or harsh stars suggest fewer, harder-won alliances — quality over quantity is written in the chart, not a consolation prize.",
        question: "Do the people at my shoulder make me larger or smaller?"
    )

    static let fuqi = PalaceReading(
        name: "夫妻", nameEn: "Partnership Palace",
        domain: "The architecture of your closest bond — not just romance, but the shape of the commitment you build with one person. It shows the partner you draw toward you, the patterns you repeat in intimacy, and the lesson love keeps offering until you learn it.",
        howToRead: "Stars here describe the partner's temperament and the relationship's texture. Auspicious stars ease the bond; challenging stars don't forbid love — they name the exact conversation the relationship will keep demanding.",
        question: "What pattern do my closest relationships keep asking me to rewrite?"
    )

    static let zinü = PalaceReading(
        name: "子女", nameEn: "Children Palace",
        domain: "Legacy in motion — children, students, and everything you create that outlives the moment you made it. It shows your nurturing style, how you handle those who depend on you, and the way your influence passes downstream.",
        howToRead: "Bright stars here indicate flourishing juniors and creative output; challenging stars point to lessons in letting those you raise make their own mistakes.",
        question: "What do I want to pass on that money cannot carry?"
    )

    static let caibo = PalaceReading(
        name: "财帛", nameEn: "Wealth Palace",
        domain: "Your relationship with resources — how money moves toward you, through you, and away from you. Not a bank balance but a temperament: earning style, spending reflexes, whether abundance feels like safety or like a number that never settles.",
        howToRead: "Wealth stars (Wu Qu, Tian Fu, Tai Yin, Lu Cun) promise accumulation through different doors — discipline, stewardship, intuition. Sha stars here don't mean poverty; they mean money earned through risk, or lessons learned through flow.",
        question: "Does money in my hands circulate or stagnate — and whose voice taught me that?"
    )

    static let jie = PalaceReading(
        name: "疾厄", nameEn: "Health Palace",
        domain: "The body's ledger — constitution, vulnerability, and the places where stress files its complaints. This palace reads physical tendencies and, beneath them, the emotional habits your body keeps score of.",
        howToRead: "Gentle stars suggest resilient constitution; sharper stars flag the zones to tend early. In classical practice this palace is read preventively — a map for maintenance, never a verdict.",
        question: "What is my body saying that my schedule keeps talking over?"
    )

    static let qianyi = PalaceReading(
        name: "迁移", nameEn: "Travel Palace",
        domain: "Life beyond your walls — how the world receives you when you leave home. Movement, relocation, foreign places, public life. Some charts bloom on the road; some build empires from a fixed address. This palace knows which.",
        howToRead: "Fortunate stars here favor travel, relocation, and external opportunity; sparse stars suggest your power grows best near your roots — both are strategies, not limits.",
        question: "Does my life expand when I move — and where exactly?"
    )

    static let jiaoyou = PalaceReading(
        name: "交友", nameEn: "Friends Palace",
        domain: "The wider circle — friends, colleagues, the people who owe you nothing and choose you anyway. It shows the company you keep and the company you are: whether your network lifts, whether your kindness is repaid or spent.",
        howToRead: "Noble stars promise true allies at the right hour; harsh stars counsel discernment — help freely given, but trust verified. The old name for this palace is 'servants'; read it as who stands with you when the ledger is closed.",
        question: "Who would show up if I asked for nothing?"
    )

    static let guanlu = PalaceReading(
        name: "官禄", nameEn: "Career Palace",
        domain: "Your public work — vocation, ambition, the shape of your contribution. Not just the job title but the role you keep being cast in: builder, advisor, healer, breaker of old forms. This palace shows where effort compounds into meaning.",
        howToRead: "Commanding stars suit leadership and institution-building; agile stars favor craft and independence. The brightest career is the one this palace keeps pointing at while you're busy pointing elsewhere.",
        question: "What work would I still do if the title were removed?"
    )

    static let tianzai = PalaceReading(
        name: "田宅", nameEn: "Property Palace",
        domain: "The ground beneath you — home, land, assets, and the felt sense of shelter. How you build your nest, how you hold property, whether 'home' is a place for you or a feeling you carry between places.",
        howToRead: "Strong stars here favor real estate and stable foundations; restless stars suggest homes built and left, or security found in portability. Classically this palace also reads family property and inheritance.",
        question: "What does safety actually look like in my life — walls, or people?"
    )

    static let fude = PalaceReading(
        name: "福德", nameEn: "Well-Being Palace",
        domain: "The inner weather — your capacity for joy, rest, and meaning. The palace of your mental and spiritual life: where your mind goes when it's free, what nourishes you, what your peace is made of and what threatens it.",
        howToRead: "Serene stars promise an easy well of contentment; restless or contemplative stars point to a rich but demanding inner life — the palace where happiness is practiced, not found.",
        question: "When was the last time I felt genuinely pleased to be alive?"
    )

    static let fumu = PalaceReading(
        name: "父母", nameEn: "Parents Palace",
        domain: "The first authority — parents, elders, institutions that shaped you before you chose anything. Your inheritance beyond money: expectations, protection, the voice in your head that sounds like someone else. Also reads your bond with elders and mentors.",
        howToRead: "Harmonious stars indicate supportive elders and inherited ease; strained stars suggest early independence — strength built where support was thin, and forgiveness owed mostly to yourself.",
        question: "Whose approval am I still spending my life to earn?"
    )
}
