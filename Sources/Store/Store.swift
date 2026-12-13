import Foundation
import Combine

final class Store: ObservableObject {
    @Published var entries: [Entry] = []
    @Published var accounts: [Account] = []
    @Published var freqItems: [FreqItem] = []

    private let defaults = UserDefaults.standard
    private let entryKey = "entries"
    private let accountKey = "accounts"
    private let freqKey = "freq_items"

    init() {
        loadEntries()
        loadAccounts()
        loadFreqItems()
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

    // MARK: - Freq Items
    private func loadFreqItems() {
        guard let data = defaults.data(forKey: freqKey) else { return }
        if let decoded = try? JSONDecoder().decode([FreqItem].self, from: data) {
            freqItems = decoded
        }
    }

    func saveFreqItems() {
        if let data = try? JSONEncoder().encode(freqItems) {
            defaults.set(data, forKey: freqKey)
        }
    }

    func addFreqItem(_ item: FreqItem) {
        freqItems.append(item)
        saveFreqItems()
    }

    func updateFreqItem(_ item: FreqItem) {
        if let idx = freqItems.firstIndex(where: { $0.id == item.id }) {
            freqItems[idx] = item
        } else {
            freqItems.append(item)
        }
        saveFreqItems()
    }

    func deleteFreqItem(id: String) {
        freqItems.removeAll { $0.id == id }
        saveFreqItems()
    }

    // MARK: - 归档导出 / 导入
    /// 导出全部数据为 JSON 归档，可在另一台同软件里导入读取
    func exportArchiveData() -> Data? {
        let payload: [String: Any] = [
            "version": 1,
            "exportedAt": AppDate.stampString(),
            "entries": entries.map(Self.entryJSON),
            "accounts": accounts.map(Self.accountJSON),
            "freqItems": freqItems.map(Self.freqJSON)
        ]
        return try? JSONSerialization.data(withJSONObject: payload, options: [.prettyPrinted])
    }

    /// 读取归档数据并合并进本地，id 重新生成，旧条目缺 ym 时兜底为当前月
    func importArchive(data: Data) throws {
        guard let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw ArchiveError.invalidFormat
        }
        let now = AppDate.currentYm()

        if let arr = obj["entries"] as? [[String: Any]] {
            for e in arr {
                let entry = Entry(
                    id: UUID().uuidString,
                    category: e["category"] as? String ?? "",
                    product: e["product"] as? String ?? "",
                    buyer: e["buyer"] as? String ?? "",
                    accountId: e["accountId"] as? String ?? "",
                    currency: e["currency"] as? String ?? "CNY",
                    amount: (e["amount"] as? NSNumber)?.doubleValue ?? 0,
                    isIncome: e["isIncome"] as? Bool ?? false,
                    note: e["note"] as? String ?? "",
                    date: e["date"] as? String ?? "",
                    ym: e["ym"] as? String ?? now
                )
                entries.insert(entry, at: 0)
            }
        }

        if let arr = obj["accounts"] as? [[String: Any]] {
            for a in arr {
                let account = Account(
                    id: UUID().uuidString,
                    name: a["name"] as? String ?? "",
                    type: a["type"] as? String ?? "bank",
                    bank: a["bank"] as? String ?? "",
                    last4: a["last4"] as? String ?? "",
                    currency: a["currency"] as? String ?? "CNY"
                )
                accounts.append(account)
            }
        }

        if let arr = obj["freqItems"] as? [[String: Any]] {
            for f in arr {
                let item = FreqItem(
                    id: UUID().uuidString,
                    name: f["name"] as? String ?? "",
                    category: f["category"] as? String ?? "",
                    currency: f["currency"] as? String ?? "CNY",
                    amount: (f["amount"] as? NSNumber)?.doubleValue ?? 0,
                    isIncome: f["isIncome"] as? Bool ?? false,
                    note: f["note"] as? String ?? ""
                )
                freqItems.append(item)
            }
        }

        saveEntries()
        saveAccounts()
        saveFreqItems()
    }

    private static func entryJSON(_ e: Entry) -> [String: Any] {
        [
            "id": e.id,
            "category": e.category,
            "product": e.product,
            "buyer": e.buyer,
            "accountId": e.accountId,
            "currency": e.currency,
            "amount": e.amount,
            "isIncome": e.isIncome,
            "note": e.note,
            "date": e.date,
            "ym": e.ym
        ]
    }

    private static func accountJSON(_ a: Account) -> [String: Any] {
        [
            "id": a.id,
            "name": a.name,
            "type": a.type,
            "bank": a.bank,
            "last4": a.last4,
            "currency": a.currency
        ]
    }

    private static func freqJSON(_ f: FreqItem) -> [String: Any] {
        [
            "id": f.id,
            "name": f.name,
            "category": f.category,
            "currency": f.currency,
            "amount": f.amount,
            "isIncome": f.isIncome,
            "note": f.note
        ]
    }
}

enum ArchiveError: Error {
    case invalidFormat
}
