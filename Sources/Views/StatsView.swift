import SwiftUI

struct StatsView: View {
    @EnvironmentObject private var store: Store

    private var expenseByCategory: [(name: String, total: Double, currency: String)] {
        let filtered = store.entries.filter { !$0.isIncome }
        let grouped = Dictionary(grouping: filtered, by: { $0.category })
        return grouped.map {
            ($0.key, $0.value.map(\.amount).reduce(0, +), $0.value.first?.currency ?? "CNY")
        }
        .sorted { $0.total > $1.total }
    }

    private var maxTotal: Double { expenseByCategory.map(\.total).max() ?? 0 }

    var body: some View {
        List {
            Section {
                if expenseByCategory.isEmpty {
                    Text("暂无支出数据").foregroundColor(.secondary)
                } else {
                    ForEach(Array(expenseByCategory.enumerated()), id: \.offset) { _, item in
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(item.name)
                                Spacer()
                                Text("\(Catalog.currencySymbol(item.currency)) \(item.total, specifier: "%.2f")")
                            }
                            GeometryReader { geo in
                                let ratio = maxTotal > 0 ? CGFloat(item.total / maxTotal) : 0
                                ZStack(alignment: .leading) {
                                    Capsule().fill(Color.m3SurfaceVariant).frame(height: 10)
                                    Capsule().fill(Color.m3Primary)
                                        .frame(width: geo.size.width * ratio, height: 10)
                                }
                            }
                            .frame(height: 10)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("收支统计")
    }
}
