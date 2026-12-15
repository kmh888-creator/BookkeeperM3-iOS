import Foundation

extension Account {
    /// 官方品牌图标资源名（CI 生成的 Assets.xcassets imageset），没有对应品牌图时返回 nil
    func brandAsset() -> String? {
        switch type {
        case "wechat": return "ic_wechat"
        case "alipay": return "ic_alipay"
        case "digitalrmb": return "ic_digitalrmb"
        case "yangchengtong": return "ic_yangchengtong"
        case "paypal": return "ic_paypal"
        case "venmo": return "ic_venmo"
        case "cashapp": return "ic_cashapp"
        case "wise": return "ic_wise"
        default: return nil
        }
    }
}
