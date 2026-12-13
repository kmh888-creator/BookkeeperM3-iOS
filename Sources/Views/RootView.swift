import SwiftUI

struct RootView: View {
    @EnvironmentObject private var store: Store
    @State private var tab = 0
    @State private var showEntry = false
    @State private var showFreq = false
    @State private var showAccount = false
    @State private var editingFreq: FreqItem? = nil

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
                FreqListView(editing: $editingFreq)
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button { showFreq = true } label: {
                                Image(systemName: "plus")
                            }
                        }
                    }
            }
            .tabItem { Label("常用", systemImage: "star") }
            .tag(2)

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
            .tag(3)

            NavigationStack {
                SettingsView()
            }
            .tabItem { Label("设置", systemImage: "gearshape") }
            .tag(4)
        }
        .sheet(isPresented: $showEntry) {
            EntrySheetView()
        }
        .sheet(isPresented: $showFreq) {
            FreqSheetView()
        }
        .sheet(item: $editingFreq) { item in
            FreqSheetView(initial: item)
        }
    }
}
