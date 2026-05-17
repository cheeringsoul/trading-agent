# Watchtower iOS · SwiftUI 工程

把 `watchtower-flow.html` 原型完整移植成 native iOS app。**已封装为可以直接用 Xcode 打开的工程。**

## 🚀 运行

```bash
open Watchtower.xcodeproj
```

Xcode 打开后选模拟器（iPhone 15 / 16 / 任意 iOS 17+ 设备），⌘R 运行。

**最低要求**：Xcode 15.0+ / iOS 17.0+ / Swift 5

## 📁 工程结构

```
Watchtower-iOS/
├── README.md
├── Watchtower.xcodeproj/                  ← Xcode 工程元数据
│   ├── project.pbxproj
│   ├── project.xcworkspace/
│   └── xcshareddata/xcschemes/Watchtower.xcscheme
└── Watchtower/                            ← 源代码 + 资源
    ├── Assets.xcassets/                   ← 资源（App Icon、Accent Color）
    │   ├── AppIcon.appiconset/
    │   └── AccentColor.colorset/          ← 莱姆绿 #6ECC54
    ├── WatchtowerApp.swift                ← @main 入口
    ├── Theme.swift                        ← 颜色/字体 token
    ├── Models.swift                       ← 数据类型
    ├── MockData.swift                     ← 假数据
    ├── RootView.swift                     ← 顶层容器 + AppState
    ├── Common.swift                       ← 公用 UI（PulseBar/Tab/FAB/Sparkline 等）
    │
    ├── IntelScreen.swift                  ← 情报页（含距上次/AI 简报/6 sub-tab）
    ├── RegimeView.swift                   ← 态势子页（用 PulseRing）
    ├── PulseRing.swift                    ← ★ Canvas 走势聚类环
    ├── MoversView.swift                   ← 异动子页（用 FocusCard）
    ├── FocusCard.swift                    ← ★ AI 焦点卡（嵌 mini K 线）
    ├── CandlestickChart.swift             ← ★ Canvas K 线
    ├── NewsView.swift                     ← 资讯子页
    │
    ├── FavScreen.swift                    ← 自选页（toggle: 自选/持仓）
    ├── MeScreen.swift                     ← 我的页（profile/API/偏好）
    │
    ├── SymbolDetailSheet.swift            ← Symbol 五角度全景 sheet
    ├── ChartPage.swift                    ← 全屏 K 线页
    ├── TradePage.swift                    ← 交易页（两列盘口+表单）
    └── AgentChat.swift                    ← Agent 全屏聊天
```

## 🎯 核心设计

### 视觉系统

- **莱姆绿 + 浅色**：`#6ECC54` 作为品牌主色和 AI 信号色，Bull/Bear 用更深的语义绿/红
- **颜色 token 化**：所有色值集中在 `Theme.swift`，可一键切换深色模式或换主题
- **等宽字体**：所有价格、百分比、时间戳用 monospaced，对齐美观

### 架构模式

- **AppState** (`ObservableObject`) 管理：当前 tab / 各 overlay 显隐 / 选中 symbol / 交易方向
- **3 个底部 Tab**：自选 / 情报 / 我的（手动 ZStack，不用系统 TabView，便于自定义）
- **覆盖层**：Symbol Detail = sheet（底部弹），Chart / Trade / Agent = fullScreenCover
- **情报页内 6 个 sub-tab**：态势（默认）/ 异动 / 联动 / 轮动 / 舆情 / 资讯

### 自定义图表

全部用 **SwiftUI Canvas API**（不依赖 Charts framework）：

| 组件 | 文件 | 特点 |
|---|---|---|
| **Pulse Ring** | `PulseRing.swift` | 走势聚类的空间可视化：BTC 中心 + 5 个群环绕 + 径向渐变光晕 |
| **Candlestick** | `CandlestickChart.swift` | K 线 + MA(7/25/99) 叠加 + 成交量子图 + 突破位虚线 + 当前价标签，支持 compact 模式 |
| **Sparkline** | `Common.swift` | 简化 Path 版本，自动 normalize 0-1 |

### iOS 17+ 用到的特性

- `Canvas` + `GraphicsContext` (高性能自定义绘制)
- `UnevenRoundedRectangle` (聊天气泡四角不对称)
- `NavigationStack` / `.fullScreenCover` / `.sheet`
- `ScrollView` + `.scrollIndicators(.hidden)`
- `LinearGradient` / `RadialGradient` (背景、光晕、节点)
- `Toggle(.switch)` with `.tint(.wAccent)`
- 渐变 stroke / fill on shapes

## ✅ 完成度

| 屏幕 | 状态 |
|---|---|
| 顶部 PulseBar (F&G + 搜索) | ✅ 完整 |
| 底部 3-tab 导航 | ✅ 完整 |
| Agent FAB | ✅ 完整 |
| 自选页（toggle: 自选/持仓） | ✅ 完整 |
| 我的页（profile/API/偏好/通知） | ✅ 完整 |
| 情报 · 态势（Pulse Ring + watch list） | ✅ 完整 |
| 情报 · 异动（Focus Card + mini K 线 + minor cards） | ✅ 完整 |
| 情报 · 资讯（分类新闻卡 + AI 影响解读） | ✅ 完整 |
| 情报 · 联动 / 轮动 / 舆情 | 🚧 占位（参照态势/异动模式可补全） |
| Symbol Detail Sheet（5 角度全景） | ✅ 完整 |
| K 线页（全屏 + 大块买卖按钮） | ✅ 完整 |
| 交易页（两列盘口+表单） | ✅ 完整 |
| Agent Chat 聊天 | ✅ 完整 |

**总代码量**：19 个 Swift 文件，~3500 行

## 🔌 接入真实数据（下一步）

1. **Binance API**（行情 + 交易）
   - `URLSession + AsyncSequence` 处理 WebSocket
   - K 线、盘口、最新成交都有现成 endpoints
   - Trade 页提交需要 Binance API key + secret（HMAC 签名）

2. **Anthropic Claude API**（AI 部分）
   - `URLSession` 流式响应，feed into `AgentChat`
   - 把市场数据 + 用户持仓打包成 prompt，让 Claude 输出 verdict / focus
   - AI 简报 / 态势 verdict / Focus Card 都由 LLM 实时生成

3. **存储**
   - API key → `Keychain`（不要明文 UserDefaults）
   - 自选 symbols → `@AppStorage` 或 SwiftData
   - 持仓状态 → SwiftData 模型 + 远端同步

4. **生产化**
   - 加 launch screen / app icon（1024×1024 PNG 放 `AppIcon.appiconset/`）
   - Dark mode：color token 加 `Color(light:dark:)` variants
   - 错误状态、加载状态、空状态
   - 网络重连、断线提示
   - 单元测试（核心 ViewModel 逻辑）

## 📝 注意事项

- 工程默认 `PRODUCT_BUNDLE_IDENTIFIER = com.icheer.watchtower`，要换成你自己的 Apple 开发者团队 + Bundle ID 才能上真机
- 没有第三方依赖，全 Apple 框架（SwiftUI + Foundation），编译一次即可运行
- 模拟器和真机都能跑（targeted: iPhone + iPad）
- Preview 在每个文件底部 `#Preview { ... }`，Xcode Canvas 预览可见
