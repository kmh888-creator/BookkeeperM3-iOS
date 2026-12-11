import SwiftUI

struct RootView: View {
    @EnvironmentObject private var store: Store
    @State private var tab = 0
    @State private var showEntry = false
    @State private var showAccount = false

    var body: some View {
        TabView(selection: $tab) {
            NavigationStack {
                BillListView()
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button { showEntry = true } label: {
                                Image(systemName: "plus")
                            }
                        }
                    }
            }
            .tabItem { Label("账单", systemImage: "bookmark") }
            .tag(0)

            NavigationStack {
                StatsView()
            }
            .tabItem { Label("统计", systemImage: "chart.bar") }
            .tag(1)

            NavigationStack {
                AccountsView()
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button { showAccount = true } label: {
                                Image(systemName: "plus")
                            }
                        }
                    }
            }
            .tabItem { Label("账户", systemImage: "wallet.bifold") }
            .tag(2)
        }
        .sheet(isPresented: $showEntry) {
            EntrySheetView()
        }
        .sheet(isPresented: $showAccount) {
            AccountSheetView()
        }
    }
}
