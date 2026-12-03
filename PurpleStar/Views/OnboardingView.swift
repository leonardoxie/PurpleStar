import SwiftUI

/// 欢迎 → 排盘原理 → 功能导览 → 引导出盘。
struct OnboardingView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @State private var page = 0
    private static let pageCount = 4

    @State private var name = ""
    @State private var gender = 0   // 0 male 1 female
    @State private var birthDate = BirthClock.calendar.date(from: DateComponents(year: 1995, month: 6, day: 15)) ?? Date()
    @State private var birthTime = BirthClock.calendar.date(from: DateComponents(hour: 12, minute: 0)) ?? Date()
    @State private var unknownTime = false
    @State private var place: BirthPlace?
    @State private var showPlaceSearch = false
    @State private var isCasting = false
    @State private var errorMessage: String?
    @FocusState private var nameFocused: Bool

    var body: some View {
        VStack(spacing: 0) {
            navigationBar
            TabView(selection: $page) {
                welcomePage.tag(0)
                howItWorksPage.tag(1)
                featuresPage.tag(2)
                birthFormPage.tag(3)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .onChange(of: page) { _, _ in nameFocused = false }

            if !nameFocused {
                bottomBar
            }
        }
        .background(Theme.bgBottom.ignoresSafeArea())
        .tint(Theme.gold)
        .sheet(isPresented: $showPlaceSearch) {
            PlaceSearchView(referenceDate: birthDate) { picked in
                place = picked
            }
        }
        .alert("Something went wrong", isPresented: Binding(
            get: { errorMessage != nil }, set: { if !$0 { errorMessage = nil } })) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage ?? "")
        }
    }

    private var navigationBar: some View {
        HStack(spacing: 12) {
            if page > 0 {
                Button {
                    movePage(by: -1)
                } label: {
                    Image(systemName: "chevron.backward")
                        .font(.body.weight(.semibold))
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel("Back")
            }
            Spacer(minLength: 0)
            Button {
                complete(skipped: true)
            } label: {
                Text("Skip for now")
                    .font(.subheadline)
                    .multilineTextAlignment(.trailing)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
        }
        .buttonStyle(.borderless)
        .disabled(isCasting)
        .padding(.horizontal, 20)
        .frame(maxWidth: 560)
        .frame(maxWidth: .infinity)
    }

    private var bottomBar: some View {
        Group {
            if page == Self.pageCount - 1 || isCasting {
                ChartPrimaryAction(title: "Create my birth chart", isWorking: isCasting, action: cast)
            } else if page == 0 {
                ChartPrimaryAction(title: "Get started") { movePage(by: 1) }
            } else {
                ChartPrimaryAction(title: "Continue") { movePage(by: 1) }
            }
        }
    }

    private func movePage(by delta: Int) {
        guard !isCasting, (0..<Self.pageCount).contains(page + delta) else { return }
        nameFocused = false
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) {
            page += delta
        }
    }

    private var welcomePage: some View {
        scrollPage {
            pageHeading(step: 1, title: "Purple Star: Zi Wei Dou Shu")
            Text("A birth chart from Chinese astrology")
                .font(.subheadline)
                .foregroundStyle(Theme.gold)
            Text("Read your chart as twelve areas of life, from relationships to work. Your chart is calculated on your device.")
                .font(.body)
                .foregroundStyle(.secondary)
            LuopanView(size: verticalSizeClass == .compact ? 120 : 176, animated: !reduceMotion)
                .id(reduceMotion)
                .frame(maxWidth: .infinity)
                .accessibilityHidden(true)
                .allowsHitTesting(false)
        }
    }

    private var howItWorksPage: some View {
        scrollPage {
            pageHeading(step: 2, title: "How your chart works")
            VStack(alignment: .leading, spacing: 0) {
                guideRow("Your birth moment", icon: "clock",
                         detail: "Use the local time shown on your birth record. If you don’t know it, you can still explore a limited reading.")
                Divider()
                guideRow("True Solar Time", icon: "sun.max",
                         detail: "Local solar time follows the sun at your birthplace, not just the time on the clock.")
                Divider()
                guideRow("Your Star Map", icon: "square.grid.3x3.middle.filled",
                         detail: "Each palace is an area of life. Start with the Life Palace for the chart’s central themes.")
            }
        }
    }

    private var featuresPage: some View {
        scrollPage {
            pageHeading(step: 3, title: "Where to start")
            VStack(alignment: .leading, spacing: 0) {
                guideRow("My Full Reading", icon: "book.pages")
                Divider()
                guideRow("Daily Fortune", icon: "sun.min")
                Divider()
                guideRow("Star Twin", icon: "person.crop.circle.badge.checkmark")
                Divider()
                guideRow("Synastry 合盘", icon: "person.2")
                Divider()
                guideRow("Almanac", icon: "scroll")
                Divider()
                guideRow("Ask the Oracle 问事求签", icon: "moon.stars")
            }
        }
    }

    private func scrollPage<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16, content: content)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 24)
                .padding(.vertical, 16)
                .frame(maxWidth: 560)
                .frame(maxWidth: .infinity)
        }
    }

    private func pageHeading(step: Int, title: LocalizedStringKey) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                ProgressView(value: Double(step), total: Double(Self.pageCount))
                    .frame(maxWidth: 96)
                    .accessibilityHidden(true)
                Text("\(step) / \(Self.pageCount)")
                    .font(.footnote.monospacedDigit())
                    .foregroundStyle(.secondary)
                    .fixedSize()
            }
            .accessibilityElement(children: .combine)
            Text(title)
                .font(.largeTitle.weight(.semibold))
                .accessibilityAddTraits(.isHeader)
        }
    }

    private func guideRow(_ title: LocalizedStringKey, icon: String, detail: LocalizedStringKey? = nil) -> some View {
        Label {
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(.headline)
                if let detail {
                    Text(detail)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
        } icon: {
            Image(systemName: icon)
                .font(.body)
                .foregroundStyle(Theme.gold)
                .frame(width: 28)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var birthFormPage: some View {
        Form {
            Section {
                pageHeading(step: 4, title: "Let's cast your chart")
                    .padding(.vertical, 4)
                    .listRowBackground(Color.clear)
            }
            ChartBirthSections(
                name: $name, gender: $gender, male: 0, female: 1,
                birthDate: $birthDate, birthTime: $birthTime, unknownTime: $unknownTime,
                place: place, nameFocused: $nameFocused
            ) {
                nameFocused = false
                showPlaceSearch = true
            }
            .disabled(isCasting)
        }
        .formStyle(.grouped)
        .scrollContentBackground(.hidden)
        .scrollDismissesKeyboard(.interactively)
    }

    // MARK: - 出盘

    private func cast() {
        guard !isCasting else { return }
        nameFocused = false
        let offset = place?.offset(on: birthDate, at: unknownTime ? nil : birthTime)
        guard place == nil || offset != nil else {
            errorMessage = String(localized: "This time did not occur at the birthplace because the clocks changed. Check your birth record and enter another time.")
            return
        }
        isCasting = true
        let cal = BirthClock.calendar
        let d = cal.dateComponents([.year, .month, .day], from: birthDate)
        let t = cal.dateComponents([.hour, .minute], from: birthTime)
        let input = BirthInput(
            year: d.year ?? 1995, month: d.month ?? 1, day: d.day ?? 1,
            clockHour: unknownTime ? 0 : (t.hour ?? 12),
            clockMinute: unknownTime ? 0 : (t.minute ?? 0),
            gender: gender == 0 ? "male" : "female",
            unknownTime: unknownTime,
            longitude: place?.longitude,
            utcOffsetMinutes: offset,
            leapMonth: nil, name: name.isEmpty ? "Me" : name, province: nil, city: place?.name, birthplaceTimeZoneID: place?.timeZoneId
        )
        DispatchQueue.global(qos: .userInitiated).async {
            do {
                let result = try ZiweiEngine.shared.generate(input)
                DispatchQueue.main.async {
                    FriendsStore.shared.saveMyInput(input)
                    ChartStore.shared.archive(name: input.name ?? "Me", input: input)
                    _ = result
                    self.isCasting = false
                    self.complete(skipped: false)
                }
            } catch {
                DispatchQueue.main.async {
                    self.isCasting = false
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }

    private func complete(skipped: Bool) {
        UserDefaults.standard.set(true, forKey: "purplestar_onboarded_v1")
        NotificationCenter.default.post(name: .purpleStarOnboardingDone, object: nil)
    }
}

extension Notification.Name {
    static let purpleStarOnboardingDone = Notification.Name("purplestar_onboarding_done")
}

#Preview {
    OnboardingView()
        .preferredColorScheme(.dark)
}
