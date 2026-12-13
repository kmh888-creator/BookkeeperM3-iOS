import SwiftUI

struct FreqSheetView: View {
    @EnvironmentObject private var store: Store
    @Environment(\.dismiss) private var dismiss

    private let initial: FreqItem?
    @State private var name: String
    @State private var category: String
    @State private var currency: String
    @State private var amountText: String
    @State private var isIncome: Bool
    @State private var note: String

    private var categories: [Category] {
        isIncome ? Catalog.incomeCategories : Catalog.expenseCategories
    }

    init(initial: FreqItem? = nil) {
        self.initial = initial
        _name = State(initialValue: initial?.name ?? "")
        _category = State(initialValue: initial?.category ?? Catalog.expenseCategories.first!.name)
        _currency = State(initialValue: initial?.currency ?? "CNY")
        _amountText = State(initialValue: initial.map { String(format: "%.2f", $0.amount) } ?? "")
        _isIncome = State(initialValue: initial?.isIncome ?? false)
        _note = State(initialValue: initial?.note ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("收支", selection: $isIncome) {
                        Text("支出").tag(false)
                        Text("收入").tag(true)
                    }
                    .pickerStyle(.segmented)
                }

                Section {
                    TextField(isIncome ? "项目名称" : "商品名称", text: $name)
                }

                Section("分类") {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                        ForEach(categories) { item in
                            chip(item.name, selected: category == item.name) { category = item.name }
                        }
                    }
                    .listRowSeparator(.hidden)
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
                    TextField("金额", text: $amountText)
                        .keyboardType(.decimalPad)
                }

                Section {
                    TextField("备注（可选）", text: $note)
                }

                Section {
                    Button(initial == nil ? "保存" : "保存修改") { save() }
                        .frame(maxWidth: .infinity)
                        .foregroundColor(.m3Primary)
                }
            }
            .navigationTitle(initial == nil ? "添加常用商品" : "编辑常用商品")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") { dismiss() }
                }
            }
        }
    }

    private func save() {
        guard let amount = Double(amountText), amount > 0, !name.trimmed.isEmpty else { return }
        let item = FreqItem(
            id: initial?.id ?? UUID().uuidString,
            name: name.trimmed,
            category: category,
            currency: currency,
            amount: amount,
            isIncome: isIncome,
            note: note.trimmed
        )
        if initial != nil {
            store.updateFreqItem(item)
        } else {
            store.addFreqItem(item)
        }
        dismiss()
    }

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
