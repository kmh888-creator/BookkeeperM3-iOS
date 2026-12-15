import SwiftUI

struct AccountSheetView: View {
    @EnvironmentObject private var store: Store
    @Environment(\.dismiss) private var dismiss

    @State private var type = "bank"
    @State private var bank = Catalog.banks.first!
    @State private var last4 = ""
    @State private var name = ""

    private let accountTypes: [(code: String, label: String)] = [
        ("bank", "银行卡"), ("wechat", "微信零钱"), ("alipay", "支付宝余额"),
        ("digitalrmb", "数字人民币"), ("yangchengtong", "羊城通"),
        ("paypal", "PayPal"), ("venmo", "Venmo"), ("cashapp", "Cash App"), ("wise", "Wise")
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                        ForEach(accountTypes, id: \.code) { item in
                            chip(item.label, selected: type == item.code) { type = item.code }
                        }
                    }
                    .listRowSeparator(.hidden)
                }

                if type == "bank" {
                    Section("选择银行") {
                        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                            ForEach(Catalog.banks, id: \.self) { b in
                                chip(b, selected: bank == b) { bank = b }
                            }
                        }
                        .listRowSeparator(.hidden)
                    }
                    Section {
                        TextField("银行卡尾号（后 4 位）", text: $last4)
                            .keyboardType(.numberPad)
                    }
                } else {
                    Section {
                        TextField(fieldLabel(), text: $name)
                    }
                }

                Section {
                    Button("保存账户") { save() }
                        .frame(maxWidth: .infinity)
                        .foregroundColor(.m3Primary)
                }
            }
            .navigationTitle("添加账户")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("关闭") { dismiss() }
                }
            }
        }
    }

    private func fieldLabel() -> String {
        switch type {
        case "wechat": return "微信零钱名称"
        case "alipay": return "支付宝余额名称"
        case "digitalrmb": return "数字人民币钱包名称"
        case "yangchengtong": return "羊城通卡名"
        case "paypal": return "PayPal 账户名"
        case "venmo": return "Venmo 账户名"
        case "cashapp": return "Cash App 账户名"
        case "wise": return "Wise 账户名"
        default: return "账户名"
        }
    }

    private func save() {
        let valid: Bool = type == "bank" ? last4.count == 4 : !name.trimmed.isEmpty
        guard valid else { return }
        let account = Account(
            id: UUID().uuidString,
            name: name.trimmed,
            type: type,
            bank: bank,
            last4: last4,
            currency: "CNY"
        )
        store.addAccount(account)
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
