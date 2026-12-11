import SwiftUI

struct AccountsView: View {
    @EnvironmentObject private var store: Store

    var body: some View {
        List {
            if store.accounts.isEmpty {
                Text("还没有账户，点右上角 + 添加").foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
            } else {
                ForEach(store.accounts) { account in
                    HStack(spacing: 12) {
                        Circle()
                            .fill(Color.m3SecondaryContainer)
                            .frame(width: 44, height: 44)
                            .overlay {
                                Image(systemName: account.sfSymbol())
                                    .foregroundColor(.m3OnSecondaryContainer)
                            }
                        VStack(alignment: .leading) {
                            Text(account.displayName()).font(.headline)
                            Text(currencyLabel(account.currency))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        Spacer()
                    }
                    .swipeActions(edge: .trailing) {
                        Button(role: .destructive) {
                            store.deleteAccount(id: account.id)
                        } label: {
                            Label("删除", systemImage: "trash")
                        }
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle("账户")
    }

    private func currencyLabel(_ code: String) -> String {
        Catalog.currencies.first { $0.id == code }?.label ?? code
    }
}
