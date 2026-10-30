import SwiftUI

// MARK: - 宫位格（帝王星图的外圈十二宫）

struct PalaceCellView: View {
    let palace: Palace

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            // 宫名：英文主 + 中文金饰 + 印章
            HStack(spacing: 3) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(englishName)
                        .font(AppFont.caption(9, weight: .semibold))
                        .foregroundColor(palace.isMingGong == true ? Theme.goldBright : Theme.textPrimary)
                        .lineLimit(1)
                    Text(palace.name)
                        .font(AppFont.cjk(7))
                        .foregroundColor(Theme.gold.opacity(0.7))
                }
                Spacer(minLength: 0)
                if palace.isMingGong == true {
                    SealStamp(text: "命", size: 16, rotation: -6)
                } else if palace.isShenGong == true {
                    SealStamp(text: "身", size: 16, rotation: 4)
                }
            }

            if let ages = palace.daXianAge, ages.count == 2 {
                Text("\(ages[0])-\(ages[1])")
                    .font(AppFont.mono(6.5))
                    .foregroundColor(palace.isCurrentDaXian == true ? Theme.gold : Theme.textTertiary)
            }

            if palace.isEmpty == true {
                emptyPalace
            } else {
                starList
            }

            Spacer(minLength: 0)

            Text("\(Glossary.stem(palace.stem))\(Glossary.branch(palace.branch))")
                .font(AppFont.mono(7))
                .foregroundColor(Theme.textTertiary)
        }
        .padding(5)
        .frame(maxWidth: .infinity, minHeight: 112, alignment: .topLeading)
        .background(Theme.cardSolid.opacity(0.88))
        .overlay(
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .stroke(
                    palace.isCurrentDaXian == true ? Theme.gold.opacity(0.45) : Theme.cardStroke,
                    lineWidth: 0.7
                )
        )
        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
    }

    private var englishName: String {
        Glossary.palaceEN[palace.name] ?? palace.name
    }

    private var starList: some View {
        VStack(alignment: .leading, spacing: 2) {
            ForEach(Array(palace.stars.enumerated()), id: \.offset) { _, star in
                HStack(spacing: 2) {
                    Text(star.name)
                        .font(AppFont.caption(star.type == "major" ? 8.5 : 7, weight: star.type == "major" ? .semibold : .regular))
                        .foregroundColor(star.type == "major" ? Theme.textPrimary : Theme.textSecondary)
                        .lineLimit(1)
                    if let raw = star.brightnessRaw {
                        Text(raw)
                            .font(AppFont.caption(6))
                            .foregroundColor(Theme.textTertiary)
                    }
                    if let hua = star.siHuaMark {
                        Text(hua)
                            .font(AppFont.caption(6, weight: .bold))
                            .foregroundColor(Theme.sihuaColor(hua))
                    }
                    Spacer(minLength: 0)
                }
            }
        }
    }

    private var emptyPalace: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text("Empty · borrows")
                .font(AppFont.caption(7))
                .foregroundColor(Theme.textTertiary)
            if let borrowed = palace.borrowedStars, !borrowed.isEmpty {
                Text(borrowed.joined(separator: " "))
                    .font(AppFont.caption(7))
                    .foregroundColor(Theme.textSecondary)
                    .lineLimit(2)
            }
        }
    }
}

// MARK: - 中宫罗盘面板（命盘正中 2×2 的统一视觉核心）

struct CenterCompassPanel: View {
    let chart: ZiweiChart

    var body: some View {
        VStack(spacing: 4) {
            LuopanView(size: 118, highlightBranch: chart.mingGongBranch, animated: true, showsTrigrams: true)

            VStack(spacing: 2) {
                Text(chart.wuxingJuName)
                    .font(AppFont.cjk(10, weight: .semibold))
                    .foregroundColor(Theme.goldBright)
                + Text(" · \(Glossary.juEN[chart.wuxingJuName] ?? "")")
                    .font(AppFont.caption(8))
                    .foregroundColor(Theme.textSecondary)

                if let lunar = chart.lunarInfo {
                    Text("农历\(lunarStemBranch(lunar))年\(lunarMonthText(lunar))\(lunarDayText(lunar.lunarDay))")
                        .font(AppFont.cjk(7.5))
                        .foregroundColor(Theme.textSecondary)
                    if let pillars = lunar.fourPillars, pillars.count == 4 {
                        Text(pillars.joined(separator: " "))
                            .font(AppFont.mono(7))
                            .foregroundColor(Theme.gold.opacity(0.8))
                    }
                }

                Text("命主 \(chart.mingZhu ?? "—") · 身主 \(chart.shenZhu ?? "—")")
                    .font(AppFont.cjk(8))
                    .foregroundColor(Theme.textSecondary)

                if chart.daXians.indices.contains(chart.currentDaXianIndex) {
                    let dx = chart.daXians[chart.currentDaXianIndex]
                    Text("大限 \(dx.palaceName) \(dx.startAge)-\(dx.endAge) · 虚岁 \(chart.currentAge)")
                        .font(AppFont.caption(7.5))
                        .foregroundColor(Theme.gold.opacity(0.85))
                }
            }
            .multilineTextAlignment(.center)
        }
        .padding(8)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Theme.bgTop.opacity(0.55))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(Theme.gold.opacity(0.35), lineWidth: 0.8)
                )
        )
    }

    private func lunarStemBranch(_ lunar: LunarInfo) -> String {
        Glossary.stem(lunar.yearStem) + Glossary.branch(lunar.yearBranch)
    }

    private func lunarMonthText(_ lunar: LunarInfo) -> String {
        let months = ["", "正", "二", "三", "四", "五", "六", "七", "八", "九", "十", "冬", "腊"]
        let m = abs(lunar.lunarMonth)
        let name = m < months.count ? months[m] : "\(m)"
        return lunar.isLeapMonth ? "闰\(name)月" : "\(name)月"
    }

    private func lunarDayText(_ day: Int) -> String {
        let days = ["", "初一", "初二", "初三", "初四", "初五", "初六", "初七", "初八", "初九", "初十",
                    "十一", "十二", "十三", "十四", "十五", "十六", "十七", "十八", "十九", "二十",
                    "廿一", "廿二", "廿三", "廿四", "廿五", "廿六", "廿七", "廿八", "廿九", "三十"]
        return day < days.count ? days[day] : "\(day)"
    }
}

// MARK: - 大限时间线 chip

struct DaXianChip: View {
    let daxian: DaXian
    let isCurrent: Bool

    var body: some View {
        VStack(spacing: 2) {
            Text("\(daxian.startAge)-\(daxian.endAge)")
                .font(AppFont.mono(10, weight: .bold))
            Text(daxian.palaceName)
                .font(AppFont.cjk(9))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(
            isCurrent
                ? Theme.gold.opacity(0.22)
                : Theme.cardSolid.opacity(0.8)
        )
        .overlay(
            Capsule().stroke(isCurrent ? Theme.gold.opacity(0.7) : Theme.cardStroke, lineWidth: 0.8)
        )
        .foregroundColor(isCurrent ? Theme.goldBright : Theme.textSecondary)
        .clipShape(Capsule())
    }
}
