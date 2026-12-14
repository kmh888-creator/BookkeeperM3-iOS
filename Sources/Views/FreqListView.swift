import SwiftUI

struct FreqListView: View {
    @EnvironmentObject private var store: Store
    @Binding var editing: FreqItem?

    var body: some View {
        List {
            if store.freqItems.isEmpty {
                Text("还没有常用商品，点右上角 + 添加")
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
            } else {
                ForEach(store.freqItems) { item in
                    Button {
                        editing = item
                    } label: {
                        FreqRow(item: item)
                    }
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            store.deleteFreqItem(id: item.id)
                        } label: {
                            Label("删除", systemImage: "trash")
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("常用商品")
    }
}

private struct FreqRow: View {
    let item: FreqItem

    private var symbol: String {
        let source = item.isIncome ? Catalog.incomeCategories : Catalog.expenseCategories
        return source.first { $0.name == item.category }?.sfSymbol ?? "tag"
    }

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Color.m3SecondaryContainer)
                .frame(width: 44, height: 44)
                .overlay {
                    Image(systemName: symbol)
                        .foregroundColor(.m3OnSecondaryContainer)
                }
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name).font(.headline).lineLimit(1)
                Text("\(item.category) · \(Catalog.currencySymbol(item.currency))\(item.amount, specifier: "%.2f")")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
            }
            Spacer()
            Text("\(item.isIncome ? "+" : "-")\(Catalog.currencySymbol(item.currency))\(item.amount, specifier: "%.2f")")
                .font(.headline)
                .foregroundColor(item.isIncome ? .pink : .primary)
                .lineLimit(1)
        }
        .padding(.vertical, 4)
    }
}
