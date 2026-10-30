import SwiftUI

/// 星曜百科详情页：原型 + 性格长文 + 优势/阴影 + 事业/感情/成长
struct StarDetailView: View {
    let starName: String

    private var profile: StarProfile? { StarEncyclopedia.profile(starName) }

    var body: some View {
        ZStack {
            CosmicBackground()

            if let profile {
                ScrollView {
                    VStack(alignment: .leading, spacing: 18) {
                        header(profile)

                        section("Personality 性格") {
                            Text(profile.personality)
                                .font(AppFont.body(15))
                                .foregroundStyle(Theme.textPrimary)
                                .lineSpacing(5)
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        HStack(alignment: .top, spacing: 12) {
                            traitCard("Strengths 优势", profile.strengths, Theme.jade)
                            traitCard("Shadows 阴影", profile.shadows, Theme.vermilion)
                        }

                        section("Career 事业") {
                            Text(profile.career)
                                .font(AppFont.body(14))
                                .foregroundStyle(Theme.textSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        section("Love 感情") {
                            Text(profile.love)
                                .font(AppFont.body(14))
                                .foregroundStyle(Theme.textSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        section("Growth 成长") {
                            Text(profile.growth)
                                .font(AppFont.body(14))
                                .foregroundStyle(Theme.gold.opacity(0.95))
                                .italic()
                                .fixedSize(horizontal: false, vertical: true)
                        }

                        Spacer(minLength: 30)
                    }
                    .padding(18)
                }
            } else {
                Text("No profile for this star yet.")
                    .foregroundStyle(Theme.textSecondary)
            }
        }
        .navigationTitle(profile?.nameEn ?? starName)
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Sections

    private func header(_ p: StarProfile) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(p.name)
                    .font(AppFont.display(40))
                    .foregroundStyle(Theme.goldBright)
                Text(p.nameEn)
                    .font(AppFont.title(17))
                    .foregroundStyle(Theme.textPrimary)
            }
            Text(p.essence)
                .font(AppFont.body(14))
                .foregroundStyle(Theme.gold.opacity(0.9))
                .italic()
            GoldHairline()
        }
    }

    private func section(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(AppFont.title(15))
                .foregroundStyle(Theme.gold)
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Theme.cardSolid.opacity(0.8))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }

    private func traitCard(_ title: String, _ items: [String], _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(AppFont.title(13))
                .foregroundStyle(color)
            ForEach(items, id: \.self) { item in
                HStack(alignment: .top, spacing: 6) {
                    Text("•").foregroundStyle(color)
                    Text(item)
                        .font(AppFont.body(12))
                        .foregroundStyle(Theme.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Theme.cardSolid.opacity(0.8))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}

#Preview {
    NavigationStack {
        StarDetailView(starName: "紫微")
    }
    .preferredColorScheme(.dark)
}
