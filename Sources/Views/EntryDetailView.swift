import SwiftUI

struct EntryDetailView: View {
    let entry: Entry
    var onBack: (() -> Void)? = nil

    @EnvironmentObject private var store: Store
    @Environment(\.dismiss) private var dismiss

    private var account: Account? { store.account(by: entry.accountId) }
    private var sym: String { Catalog.currencySymbol(entry.currency) }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    DetailRow(
                        label: entry.isIncome ? "项目" : "商品",
                        value: entry.product.isEmpty ? "—" : entry.product
                    )
                    DetailRow(label: "分类", value: entry.category)
                    DetailRowAccount(label: "支付方式", account: account)
                    DetailRow(label: "币种", value: entry.currency)
                    DetailRow(
                        label: "金额",
                        value: "\(entry.isIncome ? "+" : "-")\(sym)\(entry.amount, specifier: "%.2f")",
                        accent: entry.isIncome
                    )
                    if !entry.note.isEmpty {
                        DetailRow(label: "备注", value: entry.note)
                    }
                    DetailRow(label: "时间", value: entry.date)
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle(entry.isIncome ? "收入明细" : "支出明细")
            .toolbar {
                if let onBack {
                    ToolbarItem(placement: .topBarLeading) {
                        Button { onBack() } label: {
                            Image(systemName: "chevron.backward")
                        }
                    }
                } else {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("关闭") { dismiss() }
                    }
                }
            }
        }
    }
}

private struct DetailRow: View {
    let label: String
    let value: String
    var accent: Bool = false

    var body: some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .font(.body)
                .fontWeight(.medium)
                .foregroundColor(accent ? .pink : .primary)
                .multilineTextAlignment(.trailing)
        }
        .padding(.vertical, 4)
    }
}

private struct DetailRowAccount: View {
    let label: String
    let account: Account?

    var body: some View {
        HStack {
            Text(label)
                .font(.subheadline)
                .foregroundColor(.secondary)
            Spacer()
            HStack(spacing: 8) {
                Image(systemName: account?.sfSymbol() ?? "wallet.bifold")
                    .foregroundColor(.secondary)
                Text(account?.displayName() ?? "现金")
                    .font(.body)
                    .fontWeight(.medium)
            }
        }
        .padding(.vertical, 4)
    }
}
