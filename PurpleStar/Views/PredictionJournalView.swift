import SwiftUI

// MARK: - 预言日志数据

struct Prediction: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var deadline: Date
    var createdAt: Date
    var status: String   // "open" / "kept" / "missed"
}

/// 预言日志（本地存档）：意向记录 → 期满回验 → 准确率统计
final class PredictionStore: ObservableObject {
    static let shared = PredictionStore()

    @Published var items: [Prediction] = []

    private let key = "purplestar_predictions_v1"

    private init() { load() }

    func add(_ p: Prediction) {
        items.insert(p, at: 0)
        save()
    }

    func setStatus(_ id: UUID, _ status: String) {
        guard let idx = items.firstIndex(where: { $0.id == id }) else { return }
        items[idx].status = status
        save()
    }

    func delete(at offsets: IndexSet) {
        items.remove(atOffsets: offsets)
        save()
    }

    var kept: Int { items.filter { $0.status == "kept" }.count }
    var missed: Int { items.filter { $0.status == "missed" }.count }
    var closed: Int { kept + missed }
    var accuracy: Int {
        guard closed > 0 else { return 0 }
        return Int((Double(kept) / Double(closed) * 100).rounded())
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let saved = try? JSONDecoder().decode([Prediction].self, from: data) else { return }
        items = saved
    }

    private func save() {
        if let data = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(data, forKey: key)
        }
    }
}

// MARK: - 预言日志页

struct PredictionJournalView: View {
    @ObservedObject private var store = PredictionStore.shared

    @State private var showCreate = false
    @State private var pendingDeleteID: UUID?
    @State private var newTitle = ""
    @State private var newDeadline = Calendar.current.date(byAdding: .day, value: 30, to: Date()) ?? Date()

    var body: some View {
        ZStack {
            CosmicBackground()

            List {
                statsSection
                listSection
            }
            .scrollContentBackground(.hidden)
            .background(Theme.bgBottom.ignoresSafeArea())
        }
        .navigationTitle("Prediction Journal 预言日志")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showCreate = true
                } label: {
                    Image(systemName: "plus")
                }
            }
        }
        .sheet(isPresented: $showCreate) {
            createSheet
        }
        .confirmationDialog("Delete? 删除后不可恢复",
                            isPresented: Binding(get: { pendingDeleteID != nil },
                                                 set: { if !$0 { pendingDeleteID = nil } }),
                            titleVisibility: .visible) {
            Button("Delete 删除", role: .destructive) {
                if let id = pendingDeleteID,
                   let idx = store.items.firstIndex(where: { $0.id == id }) {
                    store.delete(at: IndexSet(integer: idx))
                }
                pendingDeleteID = nil
            }
            Button("Cancel 取消", role: .cancel) { pendingDeleteID = nil }
        }
    }

    // MARK: 统计

    private var statsSection: some View {
        Section {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text("\(store.accuracy)%")
                        .font(AppFont.display(38))
                        .foregroundStyle(Theme.goldBright)
                    Text("accuracy 准确率")
                        .font(AppFont.body(13))
                        .foregroundStyle(Theme.textSecondary)
                }
                HStack(spacing: 14) {
                    statChip("Kept 应验", store.kept, Theme.jade)
                    statChip("Missed 未中", store.missed, Theme.vermilion)
                    statChip("Open 在案", store.items.filter { $0.status == "open" }.count, Theme.gold)
                }
                GoldHairline()
                Text("Record your intentions now; let time judge them later. A promise to yourself that gets measured becomes a plan. 预言对账：把意向记录在案，时间来审判。")
                    .font(AppFont.body(12))
                    .foregroundStyle(Theme.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.vertical, 6)
        }
    }

    private func statChip(_ title: String, _ value: Int, _ color: Color) -> some View {
        VStack(spacing: 2) {
            Text("\(value)")
                .font(AppFont.title(17))
                .foregroundStyle(color)
            Text(title)
                .font(AppFont.caption(9))
                .foregroundStyle(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(color.opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }

    // MARK: 列表

    private var listSection: some View {
        Section {
            if store.items.isEmpty {
                Text("No predictions yet — record one above. 还没有预言，点右上角「+」记录一条。")
                    .font(AppFont.body(13))
                    .foregroundStyle(Theme.textSecondary)
                    .padding(.vertical, 6)
            }
            ForEach(store.items) { item in
                row(item)
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        if item.status != "kept" {
                            Button("Kept 应验") { store.setStatus(item.id, "kept") }
                                .tint(Theme.jade)
                        }
                        if item.status != "missed" {
                            Button("Missed 未中") { store.setStatus(item.id, "missed") }
                                .tint(Theme.vermilion)
                        }
                        Button(role: .destructive) {
                            pendingDeleteID = item.id
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                    .swipeActions(edge: .leading) {
                        if item.status != "open" {
                            Button("Reopen 重开") { store.setStatus(item.id, "open") }
                                .tint(Theme.gold)
                        }
                    }
            }
        } header: {
            Text("Your predictions 你的预言")
                .font(AppFont.cjk(12, weight: .semibold))
                .foregroundStyle(Theme.gold.opacity(0.85))
        }
    }

    private func row(_ item: Prediction) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text(item.title)
                    .font(AppFont.body(15))
                    .foregroundStyle(Theme.textPrimary)
                Spacer()
                statusBadge(item.status)
            }
            Text("by \(item.deadline.formatted(date: .abbreviated, time: .omitted))")
                .font(AppFont.mono(11))
                .foregroundStyle(Theme.textTertiary)
        }
        .padding(.vertical, 3)
    }

    private func statusBadge(_ status: String) -> some View {
        let (label, color): (String, Color) = {
            switch status {
            case "kept": return ("Kept 应验", Theme.jade)
            case "missed": return ("Missed 未中", Theme.vermilion)
            default: return ("Open 在案", Theme.gold)
            }
        }()
        return Text(label)
            .font(AppFont.caption(10, weight: .semibold))
            .foregroundStyle(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color.opacity(0.15))
            .clipShape(Capsule())
    }

    // MARK: 新建

    private var createSheet: some View {
        NavigationStack {
            Form {
                Section("Your prediction 你的预言") {
                    TextField("e.g. I will finish the proposal by…", text: $newTitle, axis: .vertical)
                        .lineLimit(2...4)
                    DatePicker("Deadline 截止", selection: $newDeadline, displayedComponents: .date)
                }
                Section {
                    Button("Record 记录在案") {
                        let p = Prediction(id: UUID(), title: newTitle.trimmingCharacters(in: .whitespacesAndNewlines),
                                           deadline: newDeadline, createdAt: Date(), status: "open")
                        guard !p.title.isEmpty else { return }
                        store.add(p)
                        newTitle = ""
                        showCreate = false
                    }
                    .disabled(newTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .navigationTitle("New Prediction")
            .navigationBarTitleDisplayMode(.inline)
            .preferredColorScheme(.dark)
        }
    }
}

#Preview {
    NavigationStack { PredictionJournalView() }
        .preferredColorScheme(.dark)
}
