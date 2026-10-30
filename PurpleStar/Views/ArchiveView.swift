import SwiftUI

/// 存档：我的排盘历史 + 好友快捷入口（原生 List，深靛底 + 金色点缀）
struct ArchiveView: View {
    @ObservedObject private var chartStore = ChartStore.shared
    @ObservedObject private var friendsStore = FriendsStore.shared

    @State private var loadingID: UUID?
    @State private var detail: ChartResult?
    @State private var showDetail = false
    @State private var errorMessage: String?
    @State private var pendingDeleteChartID: UUID?
    @State private var pendingDeleteFriendID: UUID?

    var body: some View {
        NavigationStack {
            List {
                myChartsSection
                friendsSection
            }
            .scrollContentBackground(.hidden)
            .background(Theme.bgBottom.ignoresSafeArea())
            .navigationTitle("Archive 存档")
            .navigationDestination(isPresented: $showDetail) {
                if let detail {
                    ChartBoardView(result: detail)
                }
            }
            .alert("Could not cast the chart",
                   isPresented: Binding(get: { errorMessage != nil },
                                        set: { if !$0 { errorMessage = nil } })) {
                Button("OK", role: .cancel) { errorMessage = nil }
            } message: {
                Text(errorMessage ?? "")
            }
            .confirmationDialog("Delete? 删除后不可恢复",
                                isPresented: Binding(get: { pendingDeleteChartID != nil },
                                                     set: { if !$0 { pendingDeleteChartID = nil } }),
                                titleVisibility: .visible) {
                Button("Delete 删除", role: .destructive) {
                    if let id = pendingDeleteChartID,
                       let idx = chartStore.mine.firstIndex(where: { $0.id == id }) {
                        chartStore.delete(at: IndexSet(integer: idx))
                    }
                    pendingDeleteChartID = nil
                }
                Button("Cancel 取消", role: .cancel) { pendingDeleteChartID = nil }
            }
            .confirmationDialog("Delete? 删除后不可恢复",
                                isPresented: Binding(get: { pendingDeleteFriendID != nil },
                                                     set: { if !$0 { pendingDeleteFriendID = nil } }),
                                titleVisibility: .visible) {
                Button("Delete 删除", role: .destructive) {
                    if let id = pendingDeleteFriendID {
                        friendsStore.delete(id: id)
                    }
                    pendingDeleteFriendID = nil
                }
                Button("Cancel 取消", role: .cancel) { pendingDeleteFriendID = nil }
            }
        }
    }

    // MARK: - 我的存档

    private var myChartsSection: some View {
        Section {
            if chartStore.mine.isEmpty {
                emptyRow(
                    icon: "clock.arrow.circlepath",
                    text: "Charts you cast are saved here automatically. 每次排盘会自动存档。"
                )
            } else {
                ForEach(Array(chartStore.mine.enumerated()), id: \.element.id) { index, chart in
                    Button {
                        open(input: chart.input, id: chart.id)
                    } label: {
                        chartRow(chart)
                    }
                    .buttonStyle(.plain)
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button(role: .destructive) {
                            pendingDeleteChartID = chart.id
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }
        } header: {
            sectionHeader("My Charts", chinese: "我的存档")
        }
    }

    private func chartRow(_ chart: ArchivedChart) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "square.grid.2x2.fill")
                .font(.system(size: 15))
                .foregroundStyle(Theme.gold.opacity(0.8))
                .frame(width: 26)

            VStack(alignment: .leading, spacing: 3) {
                Text(chart.name)
                    .font(AppFont.body(16, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                Text(dateString(chart.input))
                    .font(AppFont.mono(12))
                    .foregroundStyle(Theme.gold.opacity(0.85))
                Text("\(timeString(chart.input)) · \(genderString(chart.input))")
                    .font(AppFont.caption(11))
                    .foregroundStyle(Theme.textSecondary)
            }

            Spacer(minLength: 8)

            if loadingID == chart.id {
                ProgressView().tint(Theme.gold)
            } else {
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.textTertiary)
            }
        }
        .padding(.vertical, 2)
        .contentShape(Rectangle())
    }

    // MARK: - 好友

    private var friendsSection: some View {
        Section {
            if friendsStore.friends.isEmpty {
                emptyRow(
                    icon: "person.2",
                    text: "Add friends to cast and compare their charts. 添加好友即可替TA排盘。"
                )
            } else {
                ForEach(friendsStore.friends) { friend in
                    Button {
                        open(input: friend.input, id: friend.id)
                    } label: {
                        friendRow(friend)
                    }
                    .buttonStyle(.plain)
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button(role: .destructive) {
                            pendingDeleteFriendID = friend.id
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }

            NavigationLink {
                FriendsView()
            } label: {
                Label("Manage friends 管理好友", systemImage: "person.2.badge.gearshape")
                    .font(AppFont.body(15))
                    .foregroundStyle(Theme.gold)
            }
        } header: {
            sectionHeader("Friends", chinese: "好友")
        }
    }

    private func friendRow(_ friend: Friend) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "person.crop.circle.fill")
                .font(.system(size: 17))
                .foregroundStyle(Theme.starPurple.opacity(0.85))
                .frame(width: 26)

            VStack(alignment: .leading, spacing: 3) {
                Text(friend.name)
                    .font(AppFont.body(16, weight: .semibold))
                    .foregroundStyle(Theme.textPrimary)
                Text("\(dateString(friend.input)) · \(genderString(friend.input))")
                    .font(AppFont.mono(12))
                    .foregroundStyle(Theme.textSecondary)
            }

            Spacer(minLength: 8)

            if loadingID == friend.id {
                ProgressView().tint(Theme.gold)
            } else {
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Theme.textTertiary)
            }
        }
        .padding(.vertical, 2)
        .contentShape(Rectangle())
    }

    // MARK: - 通用

    private func sectionHeader(_ english: String, chinese: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(english)
                .font(AppFont.title(15))
                .foregroundStyle(Theme.textPrimary)
            Text(chinese)
                .font(AppFont.cjk(12))
                .foregroundStyle(Theme.gold.opacity(0.85))
        }
        .textCase(nil)
    }

    private func emptyRow(icon: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .foregroundStyle(Theme.textTertiary)
            Text(text)
                .font(AppFont.body(13))
                .foregroundStyle(Theme.textSecondary)
        }
        .padding(.vertical, 6)
    }

    // MARK: - 排盘（后台计算 → 主线程推入）

    private func open(input: BirthInput, id: UUID) {
        guard loadingID == nil else { return }
        loadingID = id
        DispatchQueue.global(qos: .userInitiated).async {
            let result = try? ZiweiEngine.shared.generate(input)
            DispatchQueue.main.async {
                loadingID = nil
                if let result {
                    detail = result
                    showDetail = true
                } else {
                    errorMessage = "The engine could not cast this chart. Please try again."
                }
            }
        }
    }

    // MARK: - 格式化

    private func dateString(_ input: BirthInput) -> String {
        String(format: "%04d-%02d-%02d", input.year, input.month, input.day)
    }

    private func timeString(_ input: BirthInput) -> String {
        input.unknownTime == true
            ? "Time unknown 时辰未知"
            : String(format: "%02d:%02d", input.clockHour, input.clockMinute)
    }

    private func genderString(_ input: BirthInput) -> String {
        input.gender == "male" ? "Male 乾" : "Female 坤"
    }
}
