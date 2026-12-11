import SwiftUI

struct EntrySheetView: View {
    @EnvironmentObject private var store: Store
    @Environment(\.dismiss) private var dismiss

    @State private var isIncome = false
    @State private var amountText = ""
    @State private var product = ""
    @State private var buyer = ""
    @State private var note = ""
    @State private var category = Catalog.expenseCategories.first!.name
    @State private var accountId = ""
    @State private var currency = "CNY"

    private var categories: [Category] {
        isIncome ? Catalog.incomeCategories : Catalog.expenseCategories
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        chip("支出", selected: !isIncome) {
                            isIncome = false
                            category = Catalog.expenseCategories.first!.name
                        }
                        chip("收入", selected: isIncome) {
                            isIncome = true
                            category = Catalog.incomeCategories.first!.name
                        }
                    }
                    .listRowSeparator(.hidden)
                }

                Section {
                    TextField("金额", text: $amountText)
                        .keyboardType(.decimalPad)
                }

                Section("分类") {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                        ForEach(categories) { item in
                            chip(item.name, selected: category == item.name) { category = item.name }
                        }
                    }
                    .listRowSeparator(.hidden)
                }

                Section {
                    TextField("购买商品", text: $product)
                    TextField("购买人", text: $buyer)
                }

                Section("选择账户") {
                    if store.accounts.isEmpty {
                        Text("还没有账户，先到「账户」页添加").foregroundColor(.secondary)
                    } else {
                        ForEach(store.accounts) { acc in
                            Button {
                                accountId = acc.id
                            } label: {
                                HStack {
                                    Image(systemName: acc.sfSymbol())
                                    Text(acc.displayName())
                                    Spacer()
                                    if accountId == acc.id {
                                        Image(systemName: "checkmark").foregroundColor(.m3Primary)
                                    }
                                }
                            }
                            .foregroundColor(.primary)
                        }
                    }
                }

                Section("币种") {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                        ForEach(Catalog.currencies) { c in
                            chip("\(c.symbol) \(c.label)", selected: currency == c.id) { currency = c.id }
                        }
                    }
                    .listRowSeparator(.hidden)
                }

                Section {
                    TextField("备注（可选）", text: $note)
                }

                Section {
                    Button("保存") { save() }
                        .frame(maxWidth: .infinity)
                        .foregroundColor(.m3Primary)
                }
            }
            .navigationTitle("记一笔")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") { dismiss() }
                }
            }
            .onAppear {
                if accountId.isEmpty { accountId = store.accounts.first?.id ?? "" }
            }
        }
    }

    private func save() {
        guard let amount = Double(amountText), amount > 0 else { return }
        let entry = Entry(
            id: UUID().uuidString,
            category: category,
            product: product.trimmed,
            buyer: buyer.trimmed,
            accountId: accountId,
            currency: currency,
            amount: amount,
            isIncome: isIncome,
            note: note.trimmed,
            date: Self.dateFormatter.string(from: Date())
        )
        store.addEntry(entry)
        dismiss()
    }

    private static let dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MM-dd HH:mm"
        return f
    }()

    private func chip(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(selected ? Color.m3PrimaryContainer : Color.m3SurfaceVariant)
                .foregroundColor(selected ? Color.m3OnSecondaryContainer : Color.primary)
                .clipShape(Capsule())
        }
    }
}

private extension String {
    var trimmed: String { trimmingCharacters(in: .whitespacesAndNewlines) }
}
