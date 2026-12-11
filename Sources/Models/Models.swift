import Foundation

struct Entry: Codable, Identifiable, Equatable {
    var id: String
    var category: String
    var product: String
    var buyer: String
    var accountId: String
    var currency: String
    var amount: Double
    var isIncome: Bool
    var note: String
    var date: String
}

struct Account: Codable, Identifiable, Equatable {
    var id: String
    var name: String
    var type: String      // bank / wechat / alipay / yangchengtong
    var bank: String
    var last4: String
    var currency: String
}

struct Currency: Identifiable {
    let id: String
    let symbol: String
    let label: String
}

struct Category: Identifiable {
    let id: String
    let name: String
    let sfSymbol: String
}

enum Catalog {
    static let currencies: [Currency] = [
        Currency(id: "CNY", symbol: "¥", label: "人民币"),
        Currency(id: "USD", symbol: "$", label: "美元"),
        Currency(id: "HKD", symbol: "HK$", label: "港币"),
        Currency(id: "JPY", symbol: "JP¥", label: "日元"),
        Currency(id: "EUR", symbol: "€", label: "欧元")
    ]

    static let expenseCategories: [Category] = [
        Category(id: "餐饮", name: "餐饮", sfSymbol: "fork.knife"),
        Category(id: "交通", name: "交通", sfSymbol: "car"),
        Category(id: "购物", name: "购物", sfSymbol: "bag"),
        Category(id: "居住", name: "居住", sfSymbol: "house"),
        Category(id: "娱乐", name: "娱乐", sfSymbol: "gamecontroller"),
        Category(id: "其他", name: "其他", sfSymbol: "tag")
    ]

    static let incomeCategories: [Category] = [
        Category(id: "工资", name: "工资", sfSymbol: "banknote"),
        Category(id: "兼职", name: "兼职", sfSymbol: "arrow.up.right.circle"),
        Category(id: "红包", name: "红包", sfSymbol: "gift"),
        Category(id: "其他", name: "其他", sfSymbol: "tag")
    ]

    static let banks: [String] = [
        "工商银行", "建设银行", "农业银行", "中国银行",
        "招商银行", "交通银行", "邮储银行", "中信银行", "浦发银行", "其他"
    ]

    static func currencySymbol(_ code: String) -> String {
        currencies.first { $0.id == code }?.symbol ?? "¥"
    }
}

extension Account {
    func displayName() -> String {
        switch type {
        case "bank":
            return last4.isEmpty ? bank : "\(bank) · 尾号 \(last4)"
        case "wechat", "alipay", "yangchengtong":
            return name.isEmpty ? "羊城通" : name
        default:
            return name
        }
    }

    func sfSymbol() -> String {
        switch type {
        case "wechat": return "message.bubble"
        case "alipay": return "creditcard"
        case "yangchengtong": return "bus"
        default: return "wallet.bifold"
        }
    }
}
