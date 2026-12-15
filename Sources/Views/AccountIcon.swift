import SwiftUI

/// 账户品牌图标：有官方品牌图形时用图片，其余回退 SF Symbol
struct AccountIcon: View {
    let account: Account?
    var size: CGFloat = 22

    var body: some View {
        if let account, let asset = account.brandAsset() {
            Image(asset)
                .resizable()
                .interpolation(.high)
                .scaledToFit()
                .frame(width: size, height: size)
        } else {
            Image(systemName: account?.sfSymbol() ?? "wallet.bifold")
                .foregroundColor(.m3OnSecondaryContainer)
        }
    }
}
