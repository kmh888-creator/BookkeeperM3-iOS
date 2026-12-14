import SwiftUI

struct BillListView: View {
    @EnvironmentObject private var store: Store
    @State private var showArchive = false
    @State private var detail: Entry? = nil

    private var current: [Entry] {
        store.entries.filter { $0.ym == AppDate.currentYm() }
    }

    private var income: Double { current.filter { $0.isIncome }.map(\.amount).reduce(0, +) }
    private var expense: Double { current.filter { !$0.isIncome }.map(\.amount).reduce(0, +) }

    var body: some View {
        List {
            Section {
                Button {
                    showArchive = true
                } label: {
                    SummaryCard(income: income, expense: expense)
                }
                .buttonStyle(.plain)
            }

            Section {
                if current.isEmpty {
                    Text("本月还没有记录，点右上角 + 记一笔")
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                } else {
                    ForEach(current) { entry in
                        EntryRow(entry: entry)
                            .contentShape(Rectangle())
                            .onTapGesture { detail = entry }
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    store.deleteEntry(id: entry.id)
                                } label: {
                                    Label("删除", systemImage: "trash")
                                }
                            }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("记账本")
        .sheet(isPresented: $showArchive) {
            ArchiveSheet()
        }
        .sheet(item: $detail) { item in
            EntryDetailView(entry: item)
        }
    }
}

struct SummaryCard: View {
    let income: Double
    let expense: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("本月结余")
                .font(.subheadline)
                .foregroundColor(.secondary)
            Text("¥ \(income - expense, specifier: "%.2f")")
                .font(.title2.bold())
                .foregroundColor(.m3Primary)
            HStack {
                VStack(alignment: .leading) {
                    Text("收入").font(.caption).foregroundColor(.secondary)
                    Text("¥ \(income, specifier: "%.2f")").foregroundColor(.pink)
                }
                Spacer()
                VStack(alignment: .trailing) {
                    Text("支出").font(.caption).foregroundColor(.secondary)
                    Text("¥ \(expense, specifier: "%.2f")").foregroundColor(.red)
                }
            }
        }
        .padding(12)
    }
}

struct EntryRow: View {
    let entry: Entry
    @EnvironmentObject private var store: Store

    private var account: Account? { store.account(by: entry.accountId) }

    private var title: String {
        entry.product.isEmpty ? entry.category : entry.product
    }

    private var subtitle: [String] {
        var rows: [String] = [entry.category]
        rows.append(account?.displayName() ?? "现金")
        if !entry.note.isEmpty { rows.append(entry.note) }
        rows.append(entry.date)
        return rows
    }

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Color.m3SecondaryContainer)
                .frame(width: 44, height: 44)
                .overlay {
                    Image(systemName: categorySymbol(entry))
                        .foregroundColor(.m3OnSecondaryContainer)
                }
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.headline).lineLimit(1)
                Text(subtitle.joined(separator: " · "))
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            Spacer()
            Text("\(entry.isIncome ? "+" : "-")\(Catalog.currencySymbol(entry.currency))\(entry.amount, specifier: "%.2f")")
                .font(.headline)
                .foregroundColor(entry.isIncome ? .pink : .primary)
                .lineLimit(1)
        }
        .padding(.vertical, 4)
    }

    private func categorySymbol(_ entry: Entry) -> String {
        let source = entry.isIncome ? Catalog.incomeCategories : Catalog.expenseCategories
        return source.first { $0.name == entry.category }?.sfSymbol ?? "tag"
    }
}
