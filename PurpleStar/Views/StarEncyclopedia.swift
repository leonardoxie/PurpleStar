import Foundation

/// 十四主星百科 —— 有声音的解读（voice：判决式、第二人称、敢扎心，禁一切废话修饰词）
struct StarProfile {
    let name: String        // 中文名，如 "紫微"
    let nameEn: String      // "Zi Wei · Emperor"
    let essence: String     // ≤8 词原型
    let personality: String // 35-50 词性格断言
    let strengths: [String] // 3 条
    let shadows: [String]   // 2-3 条
    let career: String      // 20-28 词，收在钉子上
    let love: String
    let growth: String
}

enum StarEncyclopedia {

    static let profiles: [String: StarProfile] = [
        "紫微": StarProfile(
            name: "紫微",
            nameEn: "Zi Wei · Emperor",
            essence: "The throne room",
            personality: "You don't chase the room — the room arranges itself around you. Pride runs you, and honestly? It runs you well. The cost is real though: you can't ask for help without feeling like you're abdicating.",
            strengths: ["Steadies everyone in a crisis", "Natural authority, zero effort", "Fiercely loyal once earned"],
            shadows: ["Treats advice as disobedience", "Bends reality to protect your ego"],
            career: "You're unmanageable as an employee. Build your own thing — or a big thing inside someone else's. Middle ground bores you to death.",
            love: "You want an equal who kneels to no one, especially not you. Flattery bores you; a well-aimed 'no' is what wins you.",
            growth: "Ask for one small favor this week. The crown survives it. You might not."
        ),
        "天机": StarProfile(
            name: "天机",
            nameEn: "Tian Ji · Strategist",
            essence: "The mind that won't sleep",
            personality: "You think three moves ahead and rest never. Your head is a chess game that plays itself at 2 a.m. Brilliant — and exhausted. You'd rather solve a problem than feel one.",
            strengths: ["Sees the pattern before anyone", "Adapts faster than the situation", "Turns chaos into a plan"],
            shadows: ["Overthinks simple things", "Starts ten things, finishes two"],
            career: "Strategy, systems, anything with layers. You die inside routine. Change your environment every two years or you'll change it by burning it down.",
            love: "You analyze feelings instead of having them. Your partner doesn't need your solution — they need you in the room, not in your head.",
            growth: "Ship one thing this week at 80% done. Perfection is your hiding place."
        ),
        "太阳": StarProfile(
            name: "太阳",
            nameEn: "Tai Yang · Sun",
            essence: "The one who gives it away",
            personality: "You light every room and pay the electric bill yourself. Generosity is your religion, visibility is your oxygen. You give first and burn out later — quietly, then all at once.",
            strengths: ["Warms up any group instantly", "Says the true thing out loud", "Works harder than everyone visible"],
            shadows: ["Gives until resentful", "Needs the applause you pretend not to"],
            career: "Public-facing work suits you: teaching, media, leading teams. Obscurity is your punishment. Choose work where your name is on it.",
            love: "You court like a season — bright, generous, then gone. Ask for something back. It's not selfish; it's how love stays alive.",
            growth: "Do one generous thing nobody knows about. That's the difference between giving and performing."
        ),
        "武曲": StarProfile(
            name: "武曲",
            nameEn: "Wu Qu · General",
            essence: "Steel with a schedule",
            personality: "You don't do vibes. You do results, receipts, and timelines. Emotions are a language you learned late and still speak with an accent. People call you cold. You call it efficient.",
            strengths: ["Executes when others talk", "Numbers never lie to you", "Unshakable in the hard months"],
            shadows: ["Mistakes silence for strength", "Loves people like balance sheets"],
            career: "Finance, engineering, operations — anything where the scoreboard is honest. You build wealth slowly and keep it. That's the whole game.",
            love: "You show love by fixing, providing, solving. Say the actual words sometimes. They can't read your ledger.",
            growth: "Tell one person how you feel before it's useful. Not advice. Not a plan. Just the feeling."
        ),
        "天同": StarProfile(
            name: "天同",
            nameEn: "Tian Tong · Philosopher",
            essence: "Soft power, slow fire",
            personality: "You make comfort look like a philosophy — and it is. Kindness is your instinct, avoidance is your tax. You'd rather be liked than win, then wonder why you're tired and behind.",
            strengths: ["Disarms everyone instantly", "Creates calm out of nowhere", "Notices what people need"],
            shadows: ["Avoids conflict past the deadline", "Drowns in small comforts"],
            career: "Care, design, hospitality, anything human-first. You thrive where the scoreboard isn't cruel. Avoid sales cultures — they'll eat you.",
            love: "You give warmth like it's free. It isn't. Choose someone who notices your needs without a diagram.",
            growth: "Have the one uncomfortable conversation this week. Calm is not the same as peace."
        ),
        "廉贞": StarProfile(
            name: "廉贞",
            nameEn: "Lian Zhen · Judge",
            essence: "Ice, with a fire inside",
            personality: "You hold yourself to a law nobody else can see. Principled, intense, private. You'd rather be right than comfortable — and you keep score of everything, especially the betrayals.",
            strengths: ["Sees through performance instantly", "Carries enormous self-discipline", "Fights for what's fair"],
            shadows: ["Judges first, asks later", "Turns old wounds into identity"],
            career: "Law, policy, quality control, anything with standards. You're the person who says the emperor is naked. Pick employers who thank you for it.",
            love: "You love like a verdict — once in, absolute. But you remember everything. Learn to close a case, or you'll retry your partner forever.",
            growth: "Let one old grievance go without a verdict. Freedom looks like unfinished business."
        ),
        "天府": StarProfile(
            name: "天府",
            nameEn: "Tian Fu · Treasurer",
            essence: "The quiet vault",
            personality: "You collect — resources, goodwill, options — and you rarely show it. Steady is your superpower and your disguise. People mistake your calm for having no fire. They're wrong twice.",
            strengths: ["Keeps everything running", "Builds wealth without drama", "The safest hands in the room"],
            shadows: ["Hoards what should move", "Comforts away the risk worth taking"],
            career: "Management, real estate, treasury. You make institutions work. But at some point the vault has to open — fund your own idea.",
            love: "You show love through stability and provision. Add surprise before your love reads like a mortgage.",
            growth: "Spend something — money, time, effort — on a risk with no return table. Growth lives there."
        ),
        "太阴": StarProfile(
            name: "太阴",
            nameEn: "Tai Yin · Moon",
            essence: "Depth in the dark",
            personality: "You feel the room's weather before anyone speaks. Quiet, refined, private — and far stronger than you look. Your moods move in tides. Learn the tides and they stop moving you.",
            strengths: ["Reads people in seconds", "Turns beauty into comfort", "Loyal in the unglamorous hours"],
            shadows: ["Mood-driven decisions", "Hides needs until they explode"],
            career: "Design, writing, healing, finance at night — anything with taste and patience. You produce your best work alone. Guard that time.",
            love: "You love in whispers and long memory. Say the need out loud before it becomes a silence you can't explain.",
            growth: "Name one feeling today, to one person, out loud. The tide works less when it has a name."
        ),
        "贪狼": StarProfile(
            name: "贪狼",
            nameEn: "Tan Lang · Desire",
            essence: "The appetite itself",
            personality: "You want everything once and the right things twice. Charismatic, restless, magnetic — you collect experiences the way others collect savings. Boredom is your only real enemy.",
            strengths: ["Reads desire in everyone", "Starts things with impossible charm", "Makes life feel bigger"],
            shadows: ["Chases the new over the true", "Promises with your eyes, not your calendar"],
            career: "Sales, media, entertainment, anything where charm converts. You win rooms. Just make sure the thing you're selling deserves you.",
            love: "You seduce effortlessly and commit rarely. The thrill you chase in others is the one you haven't built in yourself.",
            growth: "Finish one desire you started. Depth is the one appetite you've never properly fed."
        ),
        "巨门": StarProfile(
            name: "巨门",
            nameEn: "Ju Men · Orator",
            essence: "The mouth that opens doors — and wounds",
            personality: "Words are your weapon, your gift, and your crime scene. You see the truth and say it — sometimes too early, sometimes too sharp. Silence scares you more than conflict.",
            strengths: ["Cuts to the truth in one line", "Persuades like a courtroom", "Notices what's unsaid"],
            shadows: ["Talks past the point", "Sharp tongue, soft heart, bad timing"],
            career: "Law, media, teaching, negotiation. You're lethal where words decide outcomes. Pick battles where being right actually pays.",
            love: "You win arguments and lose evenings. Your partner needs your warmth more than your accuracy.",
            growth: "Let one true thing go unsaid today. Not every truth needs a stage."
        ),
        "天相": StarProfile(
            name: "天相",
            nameEn: "Tian Xiang · Minister",
            essence: "The one who holds it together",
            personality: "You're the structure everyone leans on — fair, presentable, dependable. You give loyalty before it's earned and get surprised when it isn't returned. Your standards for yourself are the strictest in the room.",
            strengths: ["Makes systems feel humane", "Diplomatic without being fake", "Shows up, every single time"],
            shadows: ["Over-commits to ungrateful people", "Loses yourself inside your roles"],
            career: "Administration, HR, diplomacy, operations. You make teams work. But stop being the glue — build something that holds without you.",
            love: "You tend the relationship like a garden and forget you're also a plant. Choose someone who tends back.",
            growth: "Drop one obligation that exists only to keep the peace. The peace was never yours to keep."
        ),
        "天梁": StarProfile(
            name: "天梁",
            nameEn: "Tian Liang · Counselor",
            essence: "The old soul's shield",
            personality: "You carry other people's pain professionally — advice, rescue, protection. Wise before your time, and a little proud of it. You'd rather suffer than watch someone else suffer. That's noble. It's also unsustainable.",
            strengths: ["People trust you with everything", "Principled under pressure", "Turns scars into wisdom"],
            shadows: ["Plays the martyr", "Gives advice you won't take"],
            career: "Medicine, teaching, counseling, ethics. You're the one people call at midnight. Charge for it professionally; stop giving it away personally.",
            love: "You love by protecting, which sometimes looks like controlling. Let people fall — it's how they learn you'll still be there.",
            growth: "Receive help this week without converting it into a lesson. Just be the one who's held."
        ),
        "七杀": StarProfile(
            name: "七杀",
            nameEn: "Qi Sha · Warrior",
            essence: "The blade that chooses itself",
            personality: "You don't do halfway. Decisions land in your body before your head — and you trust that. Intense, independent, allergic to control. Your life has chapters, not a smooth arc. On purpose.",
            strengths: ["Acts while others deliberate", "Survives what breaks others", "Zero pretense, total nerve"],
            shadows: ["Burns bridges for sport", "Confuses intensity with intimacy"],
            career: "Founders, crisis work, surgery, competitive fields. You're made for the hard rooms. Just don't make every room a hard room.",
            love: "You love like a storm — all in, then gone. Choose someone who plants trees, not someone who runs for cover.",
            growth: "Stay in one place past the point where it gets boring. Depth is a fight too — the hardest one."
        ),
        "破军": StarProfile(
            name: "破军",
            nameEn: "Po Jun · Rebel",
            essence: "The tear-down artist",
            personality: "You end things — jobs, eras, versions of yourself — and you don't look back. Rebirth is your native climate. People call it destruction until they see what you build from the rubble. Again.",
            strengths: ["Reinvents faster than anyone", "Fearless in the unknown", "Cuts losses without guilt"],
            shadows: ["Leaves before the harvest", "Makes change an identity, not a tool"],
            career: "Turnarounds, startups, creative destruction. You're the person you call when the old way is dead. Just stay long enough to see the new way born.",
            love: "You love the beginning and leave before the middle. The middle is where the good part starts. Stay for it.",
            growth: "Rebuild one thing you broke instead of moving on. That's how rebels become architects."
        ),
    ]

    static func profile(_ name: String) -> StarProfile? {
        profiles[name]
    }
}
