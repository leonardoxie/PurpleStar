import SwiftUI

struct BirthInputView: View {
    @State private var name = ""
    @State private var isMale = true
    @State private var birthDate = BirthClock.calendar.date(from: DateComponents(year: 1990, month: 1, day: 1)) ?? Date()
    @State private var birthTime = BirthClock.calendar.date(from: DateComponents(hour: 12, minute: 0)) ?? Date()
    @State private var unknownTime = false
    @State private var place: BirthPlace?
    @State private var showPlaceSearch = false
    @FocusState private var nameFocused: Bool

    @State private var previewMeta: ChartMeta?
    @State private var previewing = false
    @State private var previewWork: DispatchWorkItem?
    @State private var previewRevision = 0

    @State private var isCasting = false
    @State private var errorMessage: String?
    @State private var result: ChartResult?

    private static let branchNames = [
        "Zi 子", "Chou 丑", "Yin 寅", "Mao 卯", "Chen 辰", "Si 巳",
        "Wu 午", "Wei 未", "Shen 申", "You 酉", "Xu 戌", "Hai 亥"
    ]

    var body: some View {
        Form {
            Section {
                Text("Birth details")
                    .font(.title2.weight(.semibold))
                    .accessibilityAddTraits(.isHeader)
                    .padding(.vertical, 4)
                    .listRowBackground(Color.clear)
            }
            ChartBirthSections(
                name: $name, gender: $isMale, male: true, female: false,
                birthDate: $birthDate, birthTime: $birthTime, unknownTime: $unknownTime,
                place: place, nameFocused: $nameFocused, showsPlaceCoordinates: true
            ) {
                nameFocused = false
                showPlaceSearch = true
            }
            .disabled(isCasting)
            previewSection
            Section {
                Text("For reflection and entertainment. Not professional advice. 仅供反思与娱乐，不构成专业建议。")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .listRowBackground(Color.clear)
            }
        }
        .formStyle(.grouped)
        .scrollContentBackground(.hidden)
        .scrollDismissesKeyboard(.interactively)
        .background(Theme.bgBottom.ignoresSafeArea())
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !nameFocused {
                ChartPrimaryAction(title: "Cast Chart", isWorking: isCasting, action: cast)
            }
        }
        .tint(Theme.gold)
        .preferredColorScheme(.dark)
        .navigationTitle("New Chart")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear(perform: schedulePreview)
        .onChange(of: birthDate) { _, _ in schedulePreview() }
        .onChange(of: birthTime) { _, _ in schedulePreview() }
        .onChange(of: unknownTime) { _, _ in schedulePreview() }
        .onChange(of: isMale) { _, _ in schedulePreview() }
        .onChange(of: place) { _, _ in schedulePreview() }
        .sheet(isPresented: $showPlaceSearch) {
            PlaceSearchView(referenceDate: birthDate) { picked in
                place = picked
            }
        }
        .alert("Cannot cast chart", isPresented: Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage ?? "")
        }
        .navigationDestination(isPresented: Binding(
            get: { result != nil },
            set: { if !$0 { result = nil } }
        )) {
            if let result {
                ChartBoardView(result: result)
            }
        }
    }

    private var previewSection: some View {
        Section {
            if previewing {
                HStack(spacing: 12) {
                    ProgressView()
                        .accessibilityHidden(true)
                    Text("Consulting the engine…")
                        .foregroundStyle(.secondary)
                }
            } else if let meta = previewMeta {
                if let solar = meta.solar {
                    previewRow("True Solar Time", value: solar.trueSolarClock,
                               note: String(format: "Δ %+.0f min", solar.totalCorrectionMinutes))
                }
                previewRow("Hour branch", value: unknownTime ? "Zi 子 (default)" : Self.branchNames[meta.hourBranch % 12])
                if meta.dayOffset != 0 {
                    Label("Late Zi hour — charts on next day 晚子时按次日", systemImage: "arrow.turn.down.right")
                        .font(.subheadline)
                        .foregroundStyle(Theme.gold)
                }
            } else {
                Text("Fill in the birth moment to see the true-solar-time correction.")
                    .foregroundStyle(.secondary)
            }
        } header: {
            Text("Live Preview")
        } footer: {
            Text("We correct your clock time for longitude and the Equation of Time, then map it onto the twelve traditional double-hours (时辰) — the rhythm this system has kept for a thousand years.")
        }
    }

    private func previewRow(_ label: LocalizedStringKey, value: String, note: String? = nil) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(label).fixedSize()
                Spacer(minLength: 0)
                previewValue(value, note: note, alignment: .trailing).fixedSize()
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(label)
                previewValue(value, note: note, alignment: .leading)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func previewValue(_ value: String, note: String?, alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: 2) {
            Text(value).monospacedDigit().fontWeight(.medium)
            if let note {
                Text(note).monospacedDigit().font(.footnote).foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - Input 构造（与 v0.1 一致，勿改动字段）

    private func makeInput() -> BirthInput? {
        let offset = place?.offset(on: birthDate, at: unknownTime ? nil : birthTime)
        guard place == nil || offset != nil else { return nil }
        let dateComponents = BirthClock.calendar.dateComponents([.year, .month, .day], from: birthDate)
        let timeComponents = BirthClock.calendar.dateComponents([.hour, .minute], from: birthTime)
        return BirthInput(
            year: dateComponents.year ?? 1990,
            month: dateComponents.month ?? 1,
            day: dateComponents.day ?? 1,
            clockHour: timeComponents.hour ?? 12,
            clockMinute: timeComponents.minute ?? 0,
            gender: isMale ? "male" : "female",
            unknownTime: unknownTime ? true : nil,
            longitude: place?.longitude,
            utcOffsetMinutes: offset,
            leapMonth: nil,
            name: name.isEmpty ? nil : name,
            province: nil,
            city: place?.name, birthplaceTimeZoneID: place?.timeZoneId
        )
    }

    // MARK: - Live Preview（防抖 300ms，后台跑真实引擎）

    private func schedulePreview() {
        previewWork?.cancel()
        previewRevision += 1
        let revision = previewRevision
        previewing = true
        guard let input = makeInput() else {
            previewMeta = nil
            previewing = false
            return
        }
        let work = DispatchWorkItem {
            let meta = try? ZiweiEngine.shared.generate(input).meta
            DispatchQueue.main.async {
                // cancel 不能中断已经在跑的引擎；不要展示旧输入的结果。
                guard revision == previewRevision else { return }
                previewMeta = meta
                previewing = false
            }
        }
        previewWork = work
        DispatchQueue.global(qos: .userInitiated)
            .asyncAfter(deadline: .now() + 0.3, execute: work)
    }

    private func cast() {
        guard !isCasting else { return }
        nameFocused = false
        guard let input = makeInput() else {
            errorMessage = String(localized: "This time did not occur at the birthplace because the clocks changed. Check your birth record and enter another time.")
            return
        }
        isCasting = true

        DispatchQueue.global(qos: .userInitiated).async {
            do {
                let chartResult = try ZiweiEngine.shared.generate(input)
                DispatchQueue.main.async {
                    self.result = chartResult
                    self.isCasting = false
                    FriendsStore.shared.saveMyInput(input)                       // 合盘对比用
                    ChartStore.shared.archive(name: input.name ?? "", input: input) // 历史归档
                }
            } catch {
                DispatchQueue.main.async {
                    self.errorMessage = error.localizedDescription
                    self.isCasting = false
                }
            }
        }
    }
}

/// 两个入口只共享呈现；各自保留原有默认值、输入映射和保存流程。
struct ChartBirthSections<Gender: Hashable>: View {
    @Binding var name: String
    @Binding var gender: Gender
    let male: Gender
    let female: Gender
    @Binding var birthDate: Date
    @Binding var birthTime: Date
    @Binding var unknownTime: Bool
    let place: BirthPlace?
    let nameFocused: FocusState<Bool>.Binding
    var showsPlaceCoordinates = false
    let searchPlace: () -> Void

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Section {
            dateRow("Birth date", selection: $birthDate, components: .date)
            if !unknownTime {
                dateRow("Birth time", selection: $birthTime, components: .hourAndMinute)
            }
            Toggle("Birth time unknown", isOn: $unknownTime)
        } header: {
            Text("Birth date and time")
        } footer: {
            if unknownTime {
                Text("The more precise your birth moment, the finer the chart. If the hour is uncertain, mark it unknown and we will read the palaces only.")
            } else {
                Text("A chart born in the late Zi hour (23:00–23:59) is cast on the next day — the classic rule. 晚子时按次日。")
            }
        }
        Section {
            Button(action: searchPlace) {
                HStack(spacing: 12) {
                    Image(systemName: "mappin.and.ellipse")
                        .foregroundStyle(Theme.gold)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 4) {
                        if let place {
                            Text(place.name).foregroundStyle(.primary)
                            if showsPlaceCoordinates {
                                Text(String(format: "Longitude %.2f° · UTC%+d:%02d",
                                            place.longitude, place.utcOffsetMinutes / 60,
                                            abs(place.utcOffsetMinutes) % 60))
                                    .font(.footnote.monospacedDigit())
                                    .foregroundStyle(.secondary)
                            }
                        } else {
                            Text("Search city or address…").foregroundStyle(Theme.gold)
                        }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.forward")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .accessibilityHidden(true)
                }
                .frame(minHeight: 44)
                .contentShape(Rectangle())
            }
            .buttonStyle(.borderless)
        } header: {
            Text("Birthplace")
        } footer: {
            Text("Search any city or address — longitude and the timezone offset for your birth date are resolved automatically.")
        }
        Section("Your Details") {
            if typeSize.isAccessibilitySize {
                genderPicker.pickerStyle(.inline)
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Gender").accessibilityHidden(true)
                    genderPicker.pickerStyle(.segmented).labelsHidden()
                }
                .padding(.vertical, 4)
            }
            TextField("Name (optional)", text: $name)
                .textContentType(.name)
                .submitLabel(.done)
                .focused(nameFocused)
                .onSubmit { nameFocused.wrappedValue = false }
        }
    }

    private var genderPicker: some View {
        Picker("Gender", selection: $gender) {
            Text("Male 男").tag(male)
            Text("Female 女").tag(female)
        }
    }

    private func dateRow(_ title: LocalizedStringKey, selection: Binding<Date>, components: DatePickerComponents) -> some View {
        let picker = DatePicker(title, selection: selection, displayedComponents: components)
            .environment(\.calendar, BirthClock.calendar)
            .environment(\.timeZone, BirthClock.calendar.timeZone)
            .datePickerStyle(.compact)
            .labelsHidden()
            .accessibilityLabel(Text(title))

        return ViewThatFits(in: .horizontal) {
            if !typeSize.isAccessibilitySize {
                HStack(spacing: 12) {
                    Text(title).fixedSize().accessibilityHidden(true)
                    Spacer(minLength: 0)
                    picker.fixedSize()
                }
            }
            VStack(alignment: .leading, spacing: 8) {
                Text(title).accessibilityHidden(true)
                picker
            }
            .padding(.vertical, 4)
        }
    }
}

struct ChartPrimaryAction: View {
    let title: LocalizedStringKey
    var isWorking = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Group {
                if isWorking {
                    HStack(spacing: 8) {
                        ProgressView().tint(Theme.bgTop).accessibilityHidden(true)
                        Text("Reading your chart… 正在排盘…")
                    }
                } else {
                    Text(title)
                }
            }
            .font(.headline)
            .foregroundStyle(Theme.bgTop)
            .multilineTextAlignment(.center)
            .frame(maxWidth: .infinity, minHeight: 44)
            .fixedSize(horizontal: false, vertical: true)
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.roundedRectangle(radius: 12))
        .tint(Theme.gold)
        .disabled(isWorking)
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
        .frame(maxWidth: 560)
        .frame(maxWidth: .infinity)
        .background {
            Theme.bgBottom.ignoresSafeArea(edges: .bottom)
        }
        .overlay(alignment: .top) { Divider().allowsHitTesting(false) }
    }
}

#Preview {
    NavigationStack { BirthInputView() }
        .preferredColorScheme(.dark)
}
