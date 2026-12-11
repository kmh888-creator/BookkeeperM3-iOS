# 记账本 iOS 版（BookkeeperM3）

按 iOS 18 / SwiftUI 重建，功能与安卓版一致：账单、统计、账户，记账含购买商品、购买人、账户、币种；账户支持银行卡（选银行 + 尾号）、微信、支付宝、羊城通。

## 目录

```
Sources/
  App.swift            入口与主题色
  Models/Models.swift 数据模型、分类、币种、银行清单
  Store/Store.swift    UserDefaults 本地存储
  Views/               账单、统计、账户、记账/账户弹窗
project.yml            XcodeGen 工程描述
ExportOptions.plist    IPA 导出签名配置
.github/workflows/ios.yml  GitHub Actions 构建 IPA
```

## 本地构建（需要 Mac + Xcode 16.4）

```bash
brew install xcodegen
xcodegen generate
open BookkeeperM3.xcodeproj
# 在 Xcode 里编译运行
```

## GitHub Actions 打包

推送代码到 `main` 或在 Actions 手动触发 `iOS IPA Build`：

- Runner：`macos-15`，Xcode 16.4，iOS 18.5 SDK
- 自动生成工程 → Archive（先做无签名编译检查）→ Export IPA
- 构建产物在 Actions 的 `BookkeeperM3-ipa` 构件里下载

## 签名说明

当前 Archive 步骤用 `CODE_SIGNING_ALLOWED=NO`，目的是先在 CI 上验证编译通过；Export IPA 步骤在没有签名材料时会失败（已设 `continue-on-error`，不影响编译检查）。

要真正出可安装 IPA，按自己的流程配置：

1. 在仓库 Settings → Secrets 里放好开发者证书（base64）、描述文件，或配置 App Store Connect API key；
2. Archive 步骤去掉 `CODE_SIGNING_ALLOWED=NO`，按自动/手动签名补 `DEVELOPMENT_TEAM`、`PROVISIONING_PROFILE_SPECIFIER`；
3. `ExportOptions.plist` 里 `method`：真机开发用 `development`，TestFlight / App Store 用 `app-store`。

未签名状态下 CI 只能验证编译，不能直接装到真机。
