import SwiftUI

struct BillListView: View {
    @EnvironmentObject private var store: Store

    private var income: Double { entries.filter { $0.isIncome }.map(\.amount).reduce(0, +) }
    private var expense: Double { entries.filter { !$0.isIncome }.map(\.amount).reduce(0, +) }
    private var entries: [Entry] { store.entries }

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 12) {
                    Text("本月结余")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    Text("¥ \(income - expense, specifier: "%.2f")")
                        .font(.largeTitle.bold())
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
                .padding(8)
            }

            if entries.isEmpty {
                Section {
                    Text("还没有记录，点右上角 + 记一笔")
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .center)
                }
            } else {
                ForEach(entries) { entry in
                    EntryRow(entry: entry)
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
        .listStyle(.insetGrouped)
        .navigationTitle("记账本")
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
        if !entry.buyer.isEmpty { rows.append("购买人：\(entry.buyer)") }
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
                Text(title).font(.headline)
                Text(subtitle.joined(separator: " · "))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
            Text("\(entry.isIncome ? "+" : "-")\(Catalog.currencySymbol(entry.currency))\(entry.amount, specifier: "%.2f")")
                .font(.headline)
                .foregroundColor(entry.isIncome ? .pink : .primary)
        }
        .padding(.vertical, 4)
    }

    private func categorySymbol(_ entry: Entry) -> String {
        let source = entry.isIncome ? Catalog.incomeCategories : Catalog.expenseCategories
        return source.first { $0.name == entry.category }?.sfSymbol ?? "tag"
    }
}
