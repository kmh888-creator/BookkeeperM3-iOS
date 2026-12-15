import Foundation

struct Entry: Codable, Identifiable, Equatable {
    var id: String
    var category: String
    var product: String
    /// 旧版遗留字段，仅用于兼容历史数据，界面不再使用
    var buyer: String
    var accountId: String
    var currency: String
    var amount: Double
    var isIncome: Bool
    var note: String
    var date: String
    /// 所属年月（yyyy-MM），用于按月结余与存档
    var ym: String

    init(
        id: String,
        category: String,
        product: String,
        buyer: String,
        accountId: String,
        currency: String,
        amount: Double,
        isIncome: Bool,
        note: String,
        date: String,
        ym: String
    ) {
        self.id = id
        self.category = category
        self.product = product
        self.buyer = buyer
        self.accountId = accountId
        self.currency = currency
        self.amount = amount
        self.isIncome = isIncome
        self.note = note
        self.date = date
        self.ym = ym
    }

    private enum CodingKeys: CodingKey {
        case id, category, product, buyer, accountId, currency, amount, isIncome, note, date, ym
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        category = try c.decodeIfPresent(String.self, forKey: .category) ?? ""
        product = try c.decodeIfPresent(String.self, forKey: .product) ?? ""
        buyer = try c.decodeIfPresent(String.self, forKey: .buyer) ?? ""
        accountId = try c.decodeIfPresent(String.self, forKey: .accountId) ?? ""
        currency = try c.decodeIfPresent(String.self, forKey: .currency) ?? "CNY"
        amount = try c.decode(Double.self, forKey: .amount)
        isIncome = try c.decode(Bool.self, forKey: .isIncome)
        note = try c.decodeIfPresent(String.self, forKey: .note) ?? ""
        date = try c.decodeIfPresent(String.self, forKey: .date) ?? ""
        ym = try c.decodeIfPresent(String.self, forKey: .ym) ?? AppDate.currentYm()
    }
}

struct Account: Codable, Identifiable, Equatable {
    var id: String
    var name: String
    var type: String      // bank / wechat / alipay / digitalrmb / yangchengtong / paypal / venmo / cashapp / wise
    var bank: String
    var last4: String
    var currency: String
}

/// 常用商品：一整套记账属性模板，记账时一键套用；支付方式在记账时再选
struct FreqItem: Codable, Identifiable, Equatable {
    var id: String
    var name: String
    var category: String
    var currency: String
    var amount: Double
    var isIncome: Bool
    var note: String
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

enum AppDate {
    private static let ymFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM"
        return f
    }()

    private static let stampFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd HH:mm"
        return f
    }()

    private static let entryFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "MM-dd HH:mm"
        return f
    }()

    static func currentYm() -> String {
        ymFormatter.string(from: Date())
    }

    static func entryDateString() -> String {
        entryFormatter.string(from: Date())
    }

    static func stampString() -> String {
        stampFormatter.string(from: Date())
    }

    /// yyyy-MM 显示为「yyyy年M月」
    static func ymLabel(_ ym: String) -> String {
        let parts = ym.split(separator: "-")
        guard parts.count == 2, let month = Int(parts[1]) else { return ym }
        return "\(parts[0])年\(month)月"
    }
}

extension Account {
    func displayName() -> String {
        switch type {
        case "bank":
            return last4.isEmpty ? bank : "\(bank) · 尾号 \(last4)"
        case "wechat":
            return name.isEmpty ? "微信零钱" : name
        case "alipay":
            return name.isEmpty ? "支付宝余额" : name
        case "digitalrmb":
            return name.isEmpty ? "数字人民币" : name
        case "yangchengtong":
            return name.isEmpty ? "羊城通" : name
        case "paypal":
            return name.isEmpty ? "PayPal 余额" : name
        case "venmo":
            return name.isEmpty ? "Venmo" : name
        case "cashapp":
            return name.isEmpty ? "Cash App" : name
        case "wise":
            return name.isEmpty ? "Wise" : name
        default:
            return name
        }
    }

    func sfSymbol() -> String {
        switch type {
        case "wechat": return "message.bubble"
        case "alipay": return "creditcard"
        case "digitalrmb": return "yensign.circle"
        case "yangchengtong": return "bus"
        case "paypal": return "creditcard"
        case "venmo": return "dollarsign.circle"
        case "cashapp": return "banknote"
        case "wise": return "arrow.left.arrow.right.circle"
        default: return "wallet.bifold"
        }
    }
}
