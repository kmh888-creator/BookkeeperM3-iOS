import Foundation
import Combine

final class Store: ObservableObject {
    @Published var entries: [Entry] = []
    @Published var accounts: [Account] = []

    private let defaults = UserDefaults.standard
    private let entryKey = "entries"
    private let accountKey = "accounts"

    init() {
        loadEntries()
        loadAccounts()
    }

    // MARK: - Entries
    private func loadEntries() {
        guard let data = defaults.data(forKey: entryKey) else { return }
        if let decoded = try? JSONDecoder().decode([Entry].self, from: data) {
            entries = decoded
        }
    }

    func saveEntries() {
        if let data = try? JSONEncoder().encode(entries) {
            defaults.set(data, forKey: entryKey)
        }
    }

    func addEntry(_ entry: Entry) {
        entries.insert(entry, at: 0)
        saveEntries()
    }

    func deleteEntry(id: String) {
        entries.removeAll { $0.id == id }
        saveEntries()
    }

    // MARK: - Accounts
    private func loadAccounts() {
        guard let data = defaults.data(forKey: accountKey) else { return }
        if let decoded = try? JSONDecoder().decode([Account].self, from: data) {
            accounts = decoded
        }
    }

    func saveAccounts() {
        if let data = try? JSONEncoder().encode(accounts) {
            defaults.set(data, forKey: accountKey)
        }
    }

    func addAccount(_ account: Account) {
        accounts.append(account)
        saveAccounts()
    }

    func deleteAccount(id: String) {
        accounts.removeAll { $0.id == id }
        saveAccounts()
    }

    func account(by id: String) -> Account? {
        accounts.first { $0.id == id }
    }
}
