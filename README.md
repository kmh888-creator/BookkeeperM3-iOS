# 记账本 iOS 版（BookkeeperM3）

按 iOS 18 / SwiftUI 重建，扁平原生风格 + 胶囊分段控件，功能与安卓版一致（不含个性化配色/风格切换）。

## 功能

- **账单**：本月收支与结余；点条目查看只读详情（商品/项目、分类、支付方式带图标、币种、金额、备注、时间）；当前月条目可左滑删除。
- **账单存档**：点顶部「本月结余」大卡片进入，按月倒序列出所有有记录的月份（当前月标「本月」）；点年月进入只读月份明细，再点条目看只读详情；全部不可改动，可逐级返回。
- **统计**：按分类展示支出构成与占比条。
- **常用商品**：保存常用商品模板（名称、分类、币种、金额、收支、备注；不含支付方式）；记账时从常用商品选择后，只保留付款方式选择，默认第一个账户，一键记账；点常用商品可编辑，左滑删除。
- **账户**：银行卡（选银行 + 尾号）、微信零钱、支付宝余额、数字人民币钱包、羊城通，以及 PayPal、Venmo、Cash App、Wise 境外钱包；除银行卡外均显示官方品牌图标（微信/支付宝/数字人民币/羊城通/PayPal/Venmo/Cash App/Wise）。
- **设置**：导出/导入 JSON 归档（归档可在另一台同软件里导入读取）；关于页显示版本号与 GitHub 仓库链接。

## 目录

```
Sources/
  App.swift            入口与主题色
  Models/Models.swift 数据模型、分类、币种、银行清单、日期工具
  Store/Store.swift    UserDefaults 本地存储、归档导入导出
  Views/               账单、存档、统计、常用、账户、记账/常用弹窗、设置
BrandIcons/            八枚品牌图原图（78px，CI 里生成各密度 imageset）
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

推送代码到 `main` 或在 Actions 手动触发 `Build Unsigned IPA`：

- Runner：`macos-15`，Xcode 16.4，iOS 18.5 SDK
- 自动生成工程 → 无签名 Archive → 打包 `BookkeeperM3-unsigned.ipa`
- 构建产物在 Actions 的 `BookkeeperM3-unsigned-ipa` 构件里下载，并自动发布到 Release v2.4

## 签名说明

当前 IPA 为无签名包，未内置任何描述文件，需要用侧载工具重签后才能安装：

- 重签参考：`codesign -f -s "证书名" Payload/BookkeeperM3.app`
- 或直接把 IPA 拖进 AltStore / Sideloadly 等工具完成签名安装

未签名状态下 CI 只能验证编译与打包，不能直接装到真机。

## 版本

| 版本 | 说明 |
|---|---|
| v1.0.x | 初版：账单、统计、账户、记账（含购买人，已在 v2 移除） |
| v2.0 | 常用商品模板、条目详情与支付方式图标、归档导入导出、按月结余与只读存档、设置归档与关于；移除购买人字段 |
| v2.1 | 收支切换改为 iOS 18 胶囊滑块样式；修复列表、结余卡片与统计占比条比例 |
| v2.2 | 账户新增微信零钱、支付宝余额、数字人民币钱包 |
| v2.3 | 账户新增境外钱包：PayPal、Venmo、Cash App、Wise |
| v2.4 | 账户图标全部换成官方品牌图形（真图素材，非手绘），微信/支付宝/数字人民币/羊城通/PayPal/Venmo/Cash App/Wise 各自独立图标 |
