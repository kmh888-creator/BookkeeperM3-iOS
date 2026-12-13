# 记账本 iOS 版（BookkeeperM3）

按 iOS 18 / SwiftUI 重建，扁平原生风格 + 胶囊分段控件，功能与安卓版一致（不含个性化配色/风格切换）。

## 功能

- **账单**：本月收支与结余；点条目查看只读详情（商品/项目、分类、支付方式带图标、币种、金额、备注、时间）；当前月条目可左滑删除。
- **账单存档**：点顶部「本月结余」大卡片进入，按月倒序列出所有有记录的月份（当前月标「本月」）；点年月进入只读月份明细，再点条目看只读详情；全部不可改动，可逐级返回。
- **统计**：按分类展示支出构成与占比条。
- **常用商品**：保存常用商品模板（名称、分类、币种、金额、收支、备注；不含支付方式）；记账时从常用商品选择后，只保留付款方式选择，默认第一个账户，一键记账；点常用商品可编辑，左滑删除。
- **账户**：银行卡（选银行 + 尾号）、微信、支付宝、羊城通。
- **设置**：导出/导入 JSON 归档（归档可在另一台同软件里导入读取）；关于页显示版本号与 GitHub 仓库链接。

## 目录

```
Sources/
  App.swift            入口与主题色
  Models/Models.swift 数据模型、分类、币种、银行清单、日期工具
  Store/Store.swift    UserDefaults 本地存储、归档导入导出
  Views/               账单、存档、统计、常用、账户、记账/常用弹窗、设置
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

## 版本

| 版本 | 说明 |
|---|---|
| v1.0.x | 初版：账单、统计、账户、记账（含购买人，已在 v2 移除） |
| v2.0 | 常用商品模板、条目详情与支付方式图标、归档导入导出、按月结余与只读存档、设置归档与关于；移除购买人字段 |
