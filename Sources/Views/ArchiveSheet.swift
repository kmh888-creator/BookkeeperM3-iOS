import SwiftUI

/// 账单存档：点「本月结余」大卡片进入，月份列表 → 只读月份明细 → 只读条目明细
struct ArchiveSheet: View {
    @EnvironmentObject private var store: Store

    private enum Stage { case months, month, entry }
    @State private var stage: Stage = .months
    @State private var selectedYm: String?
    @State private var selectedEntry: Entry?

    private var months: [(ym: String, entries: [Entry])] {
        let grouped = Dictionary(grouping: store.entries, by: { $0.ym })
        return grouped.map { ($0.key, $0.value) }.sorted { $0.ym > $1.ym }
    }

    private var nowYm: String { AppDate.currentYm() }

    var body: some View {
        NavigationStack {
            switch stage {
            case .months:
                monthsList
            case .month:
                if let ym = selectedYm {
                    MonthDetailView(
                        ym: ym,
                        entries: store.entries.filter { $0.ym == ym },
                        onBack: { stage = .months },
                        onOpen: { entry in
                            selectedEntry = entry
                            stage = .entry
                        }
                    )
                }
            case .entry:
                if let entry = selectedEntry {
                    EntryDetailView(entry: entry, onBack: { stage = .month })
                }
            }
        }
    }

    private var monthsList: some View {
        List {
            Section {
                Text("点年月查看当月收支，存档只读、不能改动")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Section {
                if months.isEmpty {
                    Text("还没有任何月份的记录")
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                } else {
                    ForEach(Array(months.enumerated()), id: \.offset) { _, group in
                        Button {
                            selectedYm = group.ym
                            stage = .month
                        } label: {
                            ArchiveMonthRow(ym: group.ym, isCurrent: group.ym == nowYm, entries: group.entries)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("账单存档")
    }
}

struct ArchiveMonthRow: View {
    let ym: String
    let isCurrent: Bool
    let entries: [Entry]

    private var income: Double { entries.filter { $0.isIncome }.map(\.amount).reduce(0, +) }
    private var expense: Double { entries.filter { !$0.isIncome }.map(\.amount).reduce(0, +) }
    private var sym: String { Catalog.currencySymbol(entries.first?.currency ?? "CNY") }

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 8) {
                    Text(AppDate.ymLabel(ym)).font(.headline)
                    if isCurrent {
                        Text("本月")
                            .font(.caption)
                            .foregroundColor(.m3Primary)
                    }
                }
                Text("收入 \(sym)\(income, specifier: "%.2f") · 支出 \(sym)\(expense, specifier: "%.2f")")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
            Text("结余 \(sym)\(income - expense, specifier: "%.2f")")
                .font(.headline)
                .foregroundColor(.m3Primary)
        }
        .padding(.vertical, 4)
    }
}

private struct MonthDetailView: View {
    let ym: String
    let entries: [Entry]
    let onBack: () -> Void
    let onOpen: (Entry) -> Void

    @EnvironmentObject private var store: Store

    private var income: Double { entries.filter { $0.isIncome }.map(\.amount).reduce(0, +) }
    private var expense: Double { entries.filter { !$0.isIncome }.map(\.amount).reduce(0, +) }
    private var sym: String { Catalog.currencySymbol(entries.first?.currency ?? "CNY") }

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        VStack(alignment: .leading) {
                            Text("收入").font(.caption).foregroundColor(.secondary)
                            Text("\(sym)\(income, specifier: "%.2f")").foregroundColor(.pink)
                        }
                        Spacer()
                        VStack(alignment: .trailing) {
                            Text("支出").font(.caption).foregroundColor(.secondary)
                            Text("\(sym)\(expense, specifier: "%.2f")").foregroundColor(.red)
                        }
                    }
                    Text("结余 \(sym)\(income - expense, specifier: "%.2f")")
                        .font(.title2.bold())
                        .foregroundColor(.m3Primary)
                }
            }

            Section {
                if entries.isEmpty {
                    Text("该月没有记录")
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                } else {
                    ForEach(entries) { entry in
                        EntryRow(entry: entry)
                            .contentShape(Rectangle())
                            .onTapGesture { onOpen(entry) }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(AppDate.ymLabel(ym))
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button { onBack() } label: {
                    Image(systemName: "chevron.backward")
                }
            }
        }
    }
}
